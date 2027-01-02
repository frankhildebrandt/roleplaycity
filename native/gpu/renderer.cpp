#include "billows.hpp"
#include "canvas.hpp"
#include "portraits.hpp"
#include "postprocess.hpp"
#include "prepare.hpp"
#include "recorder.hpp"
#include "repertoire.hpp"
#include "skyline.hpp"
#include "stamp_maps.hpp"
#include "steam.hpp"
#include "chipped.hpp"
#include "tracks.hpp"
#include "troupe.hpp"
#include "sunrays.hpp"
#include "swapchain.hpp"
#include "window_light.hpp"
#include "graphics/camera.hpp"
#include "graphics/color.hpp"
#include "graphics/draw_list.hpp"
#include "graphics/geometry.hpp"
#include "graphics/looking_glass.hpp"
#include "graphics/placements.hpp"
#include "graphics/renderer_binding.hpp"

#include <initializer_list>
#include <optional>
#include <set>
#include <utility>

namespace rpc::gpu {
namespace {
// Only the main thread touches Lua, the window and shared upload buffers.
std::function<void()> redraw(LoadingFrame& draw) {
    if (!draw || commands()) return {};
    return [&draw] {
        auto result = (*draw)();
        if (!result.valid()) throw result.get<sol::error>();
    };
}

// A Lua renderer can live longer than the display. Drop its resources before destroying the device.
struct Scene {
    explicit Scene(int size) : shadows(size) {
        materials.bake(512);
        sky.publish(frame);
        recorder.samplers.ground(stamps.texture());
    }
    // Compile what no graphics setting changes: shadows, the tree atlas and the studio.
    void warmBasics(LoadingFrame& draw) {
        const auto studio = targets.format(false);
        warm(draw, {depthStyles(shadows.depthFormat(), sky.depthFormat()), studioStyles(studio),
                    draw ? portraitStyles(Portraits::format(studio.depth)) : PipelineStyles{}});
    }
    // Compile the pipelines for the current kind of scene and its mirror image before the player can see it.
    // A client that compiles them after joining stops answering the server for so long that it gets disconnected.
    void warmScene(LoadingFrame& draw) {
        const auto format = targets.sceneFormat();
        warm(draw, {sceneStyles(format), sceneStyles(targets.mirrorFormat())});
        prepareInk(format.depth, format.color);
    }
    // One batch keeps all cores busy until the slowest program is ready.
    void warm(LoadingFrame& draw, std::initializer_list<PipelineStyles> sets) {
        PipelineStyles all;
        for (const auto& set : sets)
            all.insert(all.end(), set.begin(), set.end());
        prepare(redraw(draw), [&] { recorder.warm(all); });
    }
    Frame frame{};
    Shadows shadows;
    Skylight sky;
    WindowLight windows;
    Materials materials;
    Lamps lamps;
    Beams beams;
    Skyline skyline;
    Steam steam;
    Tracks tracks;
    Chipped chipped;
    Billows billows;
    Sunrays sunrays;
    Recorder recorder;
    Portraits portraits;
    Lawn lawn;
    StampMaps stamps;
    PostProcess post;
    Targets targets;
};

class Renderer {
  public:
    Renderer(int size, const std::function<std::string(const char*)>&, LoadingFrame draw) {
        // Scene constructors compile shaders and submit their own command buffers before the first warm-up.
        prepare(redraw(draw), [this, size] { resources.emplace(size); });
        scene().warmBasics(draw);
        live.insert(this);
    }
    Renderer(const Renderer&) = delete;
    Renderer& operator=(const Renderer&) = delete;
    ~Renderer() { live.erase(this); }
    static void release() {
        for (auto* renderer : live)
            renderer->resources.reset();
    }

    // The studio lights a single person with a fixed camera around the origin.
    void beginShadow(float x, float z, float sx, float sy, float sz, float span, sol::optional<float> height,
                     sol::optional<float> range) {
        const Vector3 focus{x, height.value_or(0), z};
        scene().frame.sun = Vector3Normalize({sx, sy, sz});
        scene().shadows.begin(0, focus, scene().frame.sun, span, range ? 80 - *range : 0.05f,
                              range ? 80 + *range : 4000);
        cast(0, false);
    }

    // Layer zero follows the camera in every frame. The wider ones stay valid until they are drawn again.
    void beginLayer(int layer, float x, float y, float z, float sx, float sy, float sz, float span) {
        if (layer < 0 || layer >= rpc::cascadeCount) throw std::out_of_range("Unknown shadow layer");
        scene().frame.sun = Vector3Normalize({sx, sy, sz});
        scene().shadows.follow(layer, {x, y, z}, scene().frame.sun, span, 100 + 2 * span);
        cast(layer, true);
    }

    void endShadow() {
        submit();
        scene().shadows.finish();
        if (nearLayer) submitPasses();
    }

    void beginCover(float x, float y, float z) {
        const auto clip = scene().sky.begin({x, y, z});
        start(1, clip, scene().sky.origin());
        scene().recorder.begin(scene().sky.pass(),
                               {SDL_GPU_TEXTUREFORMAT_R16G16_FLOAT, scene().sky.depthFormat()},
                               Program::cover, scene().frame);
    }
    void endCover() {
        scene().windows.gather(list, scene().sky.origin(), scene().lamps);
        submit();
        scene().sky.finish();
    }

    void bakeSky() {
        scene().sky.advance([&](int target, int slice) { scene().windows.bake(target, slice, scene().sky.fromAbove()); });
    }
    // Sky slices still to bake, lamps without a depth cube and bytes uploaded since the start.
    std::tuple<int, int, double> workload() {
        return {scene().sky.remaining(), scene().lamps.shadows().waiting(), static_cast<double>(uploadedBytes())};
    }
    // The mirror image of the world in level water. It keeps the proportions of the canvas.
    bool beginReflection(float height, int widest) {
        const auto w = std::min(width(), Uint32(widest));
        glass.reset();
        waterLevel = height;
        return w && scene().targets.reflect({w, std::max(1u, w * gpu::height() / width())});
    }

    // The room as a mirror on the wall shows it, from the mirrored camera. It takes the place of the water.
    bool beginGlass(const LookingGlass& shown, double x, double y, double z, double tx, double ty, double tz,
                    float fov, int widest, float seconds, sol::optional<float> farPlane, float roll) {
        const auto [w, h] = shown.pixels(width(), height(), widest);
        if (!scene().targets.reflect({Uint32(w), Uint32(h)})) return false;
        glass = shown;
        view = aim(x, y, z, tx, ty, tz, fov, roll);
        scene().frame.time = seconds;
        scene().frame.contactCount = 0;
        shoot(0, shown.crop(perspective(farPlane), scene().frame.jitter), relativeTo(view.position, x, y, z));
        scene().recorder.background(BLACK, BLACK);
        return true;
    }
    void endReflection() { finish(); }

    bool effects(const std::string& fragment, LoadingFrame draw) {
        return scene().post.setup(fragment, redraw(draw));
    }
    // Both ways to draw stay ready: straight to display values or as light for the film.
    void film(const FilmSettings& wanted, LoadingFrame draw) {
        const auto settings = wanted.resolved();
        auto& frame = scene().frame;
        frame.emission = settings.emission;
        frame.polish = settings.polish;
        frame.relief = settings.relief;
        frame.skinDepth = settings.scatter;
        frame.cloudShade = settings.cloudShade();
        frame.penumbra = settings.sunWidth();
        frame.raindrops = settings.raindrops;
        frame.folds = settings.folds;
        frame.haloFade = settings.bloom ? 0.45f : 0.0f;
        scene().skyline.show(settings.skyline);
        scene().steam.show(settings.steam);
        scene().tracks.show(settings.tracks);
        scene().chipped.show(settings.chipped);
        scene().windows.show(settings.windows, settings.daylight);
        scene().billows.show(settings.billows);
        scene().billows.publish(frame);
        scene().sunrays.show(settings.sunrays);
        scene().post.configure(settings);
        highRange().want(settings.highlights);
        scene().targets.collectLight(settings.hdr);
        scene().targets.recordAlbedo(settings.bounce || settings.chipped);
        scene().warmScene(draw);
    }
    void antialias(int level, LoadingFrame draw, sol::optional<float> focus) {
        const auto wanted = readAntialias(level);
        scene().post.antialias(wanted);
        scene().targets.trackMotion(wanted == Antialias::taa);
        // The subject mask can change the motion attachment format on the very first frame.
        if (focus) scene().targets.protectSubject(*focus > 0);
        scene().warmScene(draw);
    }
    // Draw the scene with this share of the pixels of the canvas along each side. Menus stay as they are.
    void resolution(float scale) { scene().post.resolution(scale); }
    void grade(const Look& look) { scene().post.grade(look); }
    // Applies to the next frame with effects only.
    void trance(const Trance& seen) { scene().post.trance(seen); }
    // The disc of a real lens for the next frame with effects, as its radius at infinity in heights of the picture.
    void aperture(float radius) { scene().post.aperture(radius); }
    // Ask how far away a place of the next frame with effects is, as shares from the upper left corner, and take the answer.
    void aimRange(float x, float y) { scene().post.range().aim({x, y}); }
    std::optional<float> range() { return scene().post.range().take(); }
    // Develop the next frame with effects as a photograph, or as a part of one.
    void develop(const Plate& plate, const Proof& proof) { scene().post.develop(plate, proof); }
    void sight(float meters) { scene().frame.fogDistance = meters; }
    bool beginEffects(float motion, float blur, float focus, int rays, float dt) {
        scene().targets.protectSubject(blur > 0);
        return scene().post.begin(motion, blur, focus, rays, dt);
    }
    void endEffects() {
        scene().post.surfaces(scene().targets.surfaces());
        if (scene().post.target()) submitPasses();
        if (scene().post.collectsLight()) fillAir();
        scene().post.finish(scene().frame, scene().beams, scene().skyline);
    }

    void atmosphere(float x, float y, float z, float lampsOn, float clouds, float rain, float fog,
                    float wetness, sol::optional<float> storm) {
        scene().frame.setSun({x, y, z, lampsOn});
        scene().frame.setWeather({clouds, rain, fog, wetness}, storm.value_or(0));
    }
    // Let the weather differ from place to place, once per frame after atmosphere().
    void fronts(const Vector4& between, float thunder, std::span<const float> numbers, bool shown) {
        scene().frame.setFronts(between, thunder, numbers, shown);
    }
    // Place the moon with its light and show the Milky Way, once per frame after atmosphere().
    void moon(float x, float y, float z, float light, float milky) {
        scene().frame.moon = {x, y, z, light};
        scene().frame.milky = milky;
    }
    // Let the sun draw a bow into the rain of the fronts, once per frame after atmosphere().
    void rainbow(float strength) { scene().frame.rainbow = strength; }
    // Cover the ground up to this depth and let snow fall instead of rain, once per frame after atmosphere().
    void snow(float depth) { scene().frame.snow = depth; }
    // Give the hour a light of its own, once per frame after atmosphere().
    void mood(const Vector4& glow, const Vector4& after, float ripples) {
        scene().frame.setMood(glow, after, ripples);
    }
    // Let the air above hot ground and in these columns shimmer, once per frame after atmosphere().
    void heat(float strength, float ground, std::vector<HotAir> columns) {
        scene().frame.heat = {strength, ground};
        scene().post.heat(std::move(columns));
    }
    // The light of a flash above this place, once per frame after atmosphere().
    void lightning(float x, float z, float light) {
        scene().frame.storm = {x, z, light, scene().frame.storm.w};
    }

    // Lamps in the open carry farther and show a halo.
    void light(float x, float y, float z, float radius, uint32_t rgb, float intensity,
               sol::optional<bool> open) {
        shine({x, y, z}, radius, rgb, intensity, open.value_or(false) ? rpc::Mount::open : rpc::Mount::room);
    }

    // The same for a lamp on the move, such as the light in front of a car.
    void movingLight(float x, float y, float z, float radius, uint32_t rgb, float intensity) {
        shine({x, y, z}, radius, rgb, intensity, rpc::Mount::moving);
    }

    // A lamp that shines one way, such as the headlights of a car.
    void spotLight(Vector3 position, float range, const Cone& cone, uint32_t rgb, float intensity) {
        shine(position, range, rgb, intensity, rpc::Mount::moving, cone);
    }

    // Choose among the submitted lamps for a player at this point. All passes of the frame share them.
    void illuminate(float x, float y, float z) {
        scene().lamps.publish({x, y, z}, movers);
        scene().skyline.publish();
        if (scene().post.wantsBeams()) scene().lamps.castBeams(scene().beams);
    }
    // A cone of light in the air. The haze is the least moisture that makes it visible.
    void beam(const Beam& light) {
        if (scene().post.wantsBeams()) scene().beams.add(light);
    }
    // All lamps beyond the loaded surroundings. They stay until the next call.
    void skyline(std::vector<DistantLamp> lamps) { scene().skyline.light(std::move(lamps)); }
    // Everything around that gives off steam or smoke. It stays until the next call.
    void steam(const std::vector<Plume>& sources) { scene().steam.rise(sources); }
    // Leave a cloud of spray, dust or exhaust behind. It counts its age from the frame before.
    void puff(Puff puff) {
        puff.born = scene().frame.time;
        scene().steam.puff(puff);
    }
    // Leave a footprint or a tyre mark. It counts its age from the frame before.
    void mark(Mark mark) {
        mark.born = scene().frame.time;
        scene().tracks.add(mark);
    }
    // Press plants down. Without a life the stamp lasts for the next frame only.
    void tread(Tread tread) {
        tread.born = scene().frame.time;
        scene().stamps.add(tread);
    }

    void ripple(Ripple ripple) {
        ripple.born = scene().frame.time;
        scene().stamps.add(ripple);
    }
    // Take a picture of each of these plants from all sides for Geometry:card(). It stays until the next call.
    void portraits(const std::vector<const rpc::Geometry*>& plants) {
        auto& world = scene();
        world.recorder.samplers.scene(world.materials, world.sky, world.shadows, world.targets, world.lamps, true);
        world.recorder.samplers.shine(world.windows.texture(0));
        Frame plain{};
        plain.sun = {0, 1, 0};
        plain.fogDistance = 1e6f;
        world.portraits.bake(world.recorder, plants, world.targets.format(true).depth, plain);
        world.recorder.samplers.portray(world.portraits.texture());
    }
    void showLawn(bool wanted) { scene().lawn.show(wanted); }
    // The ground of a tile for the grass around the camera. See LawnTiles.
    void lawn(float x, float z, std::span<const Vector4> samples) { scene().lawn.fill(x, z, samples); }
    // Without the closed floors, lamps from other storeys take places in the lists of a crowded building.
    void slab(Slab slab) { scene().lamps.add(std::move(slab)); }
    void saveFixtures() { scene().lamps.saveFixtures(); }
    void useFixtures() { scene().lamps.useFixtures(); }
    void shadowSize(int size) { scene().shadows.resize(size); }
    void lampShadows(bool enabled, sol::optional<int> texels, sol::optional<bool> moving) {
        scene().lamps.shadows().enable(enabled, texels.value_or(LampShadows::coarse));
        scene().lamps.spots().enable(enabled);
        scene().lamps.movers().enable(enabled && moving.value_or(false));
    }

    // Texels per side of the generated materials.
    void grain(int texels) { scene().materials.bake(texels); }

    // Collect the scenery around the lamp that needs a new depth cube. A reach of zero means there is none.
    std::tuple<float, float, float, float> beginLamp() {
        cube = scene().lamps.stale();
        if (!cube) return {0, 0, 0, 0};
        const auto at = scene().lamps.shadows().place(*cube).lamp;
        const float reach = scene().lamps.reach(*cube);
        scene().frame.pass = 1;
        list.begin(MatrixOrtho(-reach, reach, -reach, reach, -reach, reach), at);
        return {at.x, at.y, at.z, reach};
    }

    void endLamp() {
        if (!cube) throw std::logic_error("No lamp selected");
        auto& atlas = scene().lamps.shadows();
        scene().frame.origin = atlas.place(*cube).lamp;
        for (int face = 0; face < LampShadows::faces; ++face) {
            const auto clip = LampShadows::clip(face);
            scene().frame.viewProjection = MatrixToFloatV(clip);
            PassHandle pass(atlas.begin(*cube, face));
            scene().recorder.begin(pass.get(), {SDL_GPU_TEXTUREFORMAT_INVALID, atlas.format()},
                                   Program::depth, scene().frame);
            list.draw({scene().recorder}, Frustum(clip));
        }
        atlas.finish(*cube, SDL_GetTicksNS() * 1e-9);
        list.clear();
        cube.reset();
    }

    // Collect everything in front of the next moving lamp. A range of zero means there is none left.
    std::tuple<float, float, float, float, float> beginSpot(int place) {
        const auto& spots = scene().lamps.spots();
        spot = spots.next(place);
        if (!spot) return {};
        const auto& lamp = spots.at(*spot);
        start(1, Spots::clip(lamp), lamp.position);
        const auto& atlas = scene().lamps.shadows();
        pass.reset(atlas.beginSpot(*spot));
        scene().recorder.begin(pass.get(), {SDL_GPU_TEXTUREFORMAT_INVALID, atlas.format()}, Program::depth,
                               scene().frame);
        return {lamp.position.x, lamp.position.y, lamp.position.z, lamp.range,
                std::atan2(lamp.cone.axis.x, -lamp.cone.axis.z)};
    }

    // Return the place to continue with.
    int endSpot() {
        if (!spot) throw std::logic_error("No moving lamp selected");
        submit();
        pass.reset();
        return *std::exchange(spot, std::nullopt) + 1;
    }

    // Keep all people and vehicles within reach until the lamps of this frame are chosen. False if no lamp needs them.
    bool beginMovers(float x, float y, float z, float reach) {
        troupe.clear();
        props.clear();
        movers = {};
        gathering = scene().lamps.movers().enabled();
        if (!gathering) return false;
        scene().frame.pass = 1;
        scene().frame.origin = stage = {x, y, z};
        list.begin(MatrixOrtho(-reach, reach, -reach, reach, -reach, reach), stage);
        return true;
    }

    void endMovers() {
        gathering = false;
        std::swap(props, list);
        list.clear();
        movers = {props.larger(0.8f), props.larger(0)};
        troupe.gather(movers);
        for (auto* spheres : {&movers.whole, &movers.parts})
            for (auto& sphere : *spheres) sphere.center += stage;
    }

    // Draw them around each of the chosen lamps.
    void castMovers() {
        const auto& places = scene().lamps.movers().all();
        if (std::ranges::none_of(places, &MoverLamps::Place::taken)) return;
        start(1, MatrixIdentity(), stage);
        const auto& atlas = scene().lamps.shadows();
        auto& recorder = scene().recorder;
        PassHandle cubes(atlas.beginMovers());
        recorder.begin(cubes.get(), {SDL_GPU_TEXTUREFORMAT_INVALID, atlas.format()}, Program::depth, scene().frame);
        for (int place = 0; place < MoverLamps::limit; ++place) {
            if (!places[place].taken) continue;
            const auto lit = scene().lamps.movers().stage(place);
            const auto away = stage - lit.center;
            for (int face = 0; face < LampShadows::faces; ++face) {
                const auto clip = MatrixMultiply(MatrixTranslate(away.x, away.y, away.z), LampShadows::clip(face));
                const Frustum view(clip);
                atlas.aimMover(cubes.get(), place, face);
                recorder.look(clip);
                props.draw({recorder}, view);
                troupe.draw(recorder, view, {away * -1, lit.radius});
            }
        }
    }

    // Panes cover the finished scenery and figures. Light in the air lies in front of both.
    void halos() {
        submit();
        // Grass is too fine for the images in water and mirrors.
        if (scene().lawn && scene().frame.reflectionPlane.y >= 0) scene().recorder.grass(scene().lawn, scene().sky);
        list.glaze({scene().recorder});
        scene().recorder.halos(scene().lamps, scene().skyline);
    }

    void contact(float ax, float ay, float az, float bx, float by, float bz) {
        if (segments >= rpc::contactLimit) return;
        scene().frame.contact[2 * segments] = {ax, ay, az, 0};
        scene().frame.contact[2 * segments + 1] = {bx, by, bz, 0};
        ++segments;
    }

    void begin(double x, double y, double z, double tx, double ty, double tz, float fov, uint32_t sky,
               uint32_t horizon, float seconds, sol::optional<float> farPlane, sol::optional<float> centerX,
               sol::optional<sol::table> photo) {
        view = aim(x, y, z, tx, ty, tz, fov, photo ? photo->get_or("roll", 0.0f) : 0.0f);
        auto projection = perspective(farPlane);
        if (centerX) projection.m8 = 1 - 2 * *centerX / logicalWidth();
        if (photo) {
            projection.m8 += photo->get_or("sampleX", 0.0f);
            projection.m9 += photo->get_or("sampleY", 0.0f);
        }
        scene().frame.time = seconds;
        scene().frame.contactCount = std::exchange(segments, 0);
        shoot(0, projection, relativeTo(view.position, x, y, z));
        scene().recorder.background(color(sky), color(horizon));
    }

    void studio(float distance, float target, float fov, float centerX, float centerY,
                sol::optional<bool> shadow, sol::optional<float> pitch) {
        scene().post.resetShutter();
        const float tilt = pitch.value_or(0);
        view = {{0, target - distance * std::sin(tilt), -distance * std::cos(tilt)},
                {0, target, 0},
                {0, 1, 0},
                fov,
                CAMERA_PERSPECTIVE};
        auto projection = perspective(sol::nullopt);
        projection.m8 = 1 - 2 * centerX / logicalWidth();
        projection.m9 = 2 * centerY / logicalHeight() - 1;
        shoot(shadow.value_or(false) ? 3 : 2, projection);
    }

    void pose(rpc::Pose& pose, double x, double y, double z, float yaw, float first, float second, float third,
              float fourth, sol::optional<float> scale, sol::optional<float> wetness, sol::optional<bool> owner) {
        submit();
        const auto size = scale.value_or(1.0f);
        transform = MatrixMultiply(MatrixScale(size, size, size), MatrixRotateY(yaw));
        const auto offset = relativeTo(scene().frame.origin, x, y, z);
        transform.m12 = offset.x;
        transform.m13 = offset.y;
        transform.m14 = offset.z;
        if (gathering) return troupe.enter(pose, transform, {first, second, third, fourth});
        scene().recorder.pose(pose, transform, {first, second, third, fourth}, wetness.value_or(0.0f),
                              owner.value_or(false));
    }

    bool shadowPass() { return gathering || scene().recorder.shadowPass(); }

    void part(const rpc::SkinMesh& mesh, const rpc::Surface& texture, int kind, uint32_t tint,
              Vector4 detail, bool translucent, const rpc::Fabric& fabric = {}, const rpc::SkinZones& zones = {},
              bool distant = false, float lodFade = 0, float backing = 0, bool solidShadow = false) {
        if (gathering)
            return troupe.wear({&mesh.mesh(distant), transform, texture.texture(), kind, ColorNormalize(color(tint)), detail,
                                translucent, fabric, zones, lodFade, backing, solidShadow});
        scene().recorder.part(mesh.mesh(distant), transform, texture.texture(), kind, ColorNormalize(color(tint)),
                              detail, translucent, texture.patternMap(), fabric, zones, lodFade, backing, solidShadow);
    }

    bool visible(double x, double y, double z, float radius) const {
        return list.visible(x, y, z, radius);
    }

    void draw(const rpc::Geometry& geometry, float x, float y, float z, float yaw, float pitch, float roll) {
        list.add(geometry, placement(x, y, z, yaw, pitch, roll));
    }

    // Everything drawn after this is that wet and dirty, until the next call. See shaders/bodywork.glsl.
    void weathered(float wet, float dirt, float speed) { list.weather({wet, dirt, speed}); }

    void transition(const rpc::Geometry& geometry, float x, float z, float mask) {
        list.transition(geometry, x, z, mask);
    }

    // Rigid props follow the same joint matrices and actor transform as the skinned mesh.
    void attach(const rpc::Geometry& geometry, rpc::Pose& pose, const std::string& joint, float x, float y,
                float z, float yaw, float pitch, float roll) {
        if (!geometry.mesh()) return;
        const auto local = MatrixMultiply(placement(x, y, z, yaw, pitch, roll), pose.matrix(joint));
        const auto placed = MatrixMultiply(local, transform);
        if (gathering) return troupe.wear({&geometry.mesh(), placed, nullptr, 0, {1, 1, 1, 1}, {}, false});
        scene().recorder.part(geometry.mesh(), placed, nullptr, 0, {1, 1, 1, 1}, {}, false);
    }

    void particles(const Geometry& geometry) {
        if (!geometry.mesh()) return;
        submit();
        scene().recorder.geometry(geometry.mesh(), MatrixIdentity(), Layer::weather);
    }

    // Let the rain drip from roofs and canopies around the camera.
    void runoff() {
        submit();
        scene().recorder.runoff(scene().sky);
    }

    void group(rpc::StaticModel& asset, const rpc::ObjectGroups::Batch& batch) {
        list.add(asset, batch.level, batch.placements, scene().frame.pass != 1, batch.masks);
    }

    void objects(rpc::StaticModel& asset, int level, sol::stack_table values, sol::optional<bool> tilted) {
        rpc::readPlacements(values, tilted.value_or(false), placements);
        list.add(asset, level, placements, scene().frame.pass != 1);
    }

    void submit() {
        if (!gathering) list.submit({scene().recorder});
    }
    void finish() {
        submit();
        list.glaze({scene().recorder});
        scene().targets.finish();
    }

    std::tuple<float, float, float> project(double x, double y, double z) const {
        const auto offset = relativeTo(view.position, x, y, z);
        const auto distance = clip.m3 * offset.x + clip.m7 * offset.y + clip.m11 * offset.z + clip.m15;
        if (distance <= 0.01f) return {0, 0, distance};
        const auto point = Vector3Transform(offset, clip);
        return {(1 + point.x / distance) * 0.5f * logicalWidth(),
                (1 - point.y / distance) * 0.5f * logicalHeight(), distance};
    }

  private:
    // What lies on the ground and what broke off the edges, then steam, then the rays of the sun between everything.
    void fillAir() {
        auto& world = scene();
        auto* light = world.post.target();
        auto* depth = world.targets.surfaces().depth;
        const auto daylight = world.recorder.samplers.daylight();
        world.tracks.draw(light, {world.frame, world.recorder.samplers.noise(), depth, depthScale});
        if (const auto camera = world.post.lens())
            world.chipped.draw(light, world.post.extent(), {*camera, world.targets.surfaces(), world.recorder.samplers.noise()});
        world.steam.draw(light, {world.frame, world.lamps, daylight, depth, depthScale});
        if (const auto camera = world.post.lens())
            world.sunrays.draw(light, world.post.extent(), {world.frame, ViewRays(*camera), daylight, depth});
    }

    void shine(Vector3 position, float radius, uint32_t rgb, float intensity, rpc::Mount mount,
               std::optional<Cone> cone = {}) {
        if (radius <= 0 || intensity <= 0) return;
        scene().lamps.add({position, radius, rpc::Lamps::color(rgb, cone) * intensity, mount, cone});
    }

    void cast(int layer, bool clamp) {
        nearLayer = clamp && layer == 0;
        start(1, scene().shadows.clip(layer), scene().shadows.origin(layer));
        const Target format{SDL_GPU_TEXTUREFORMAT_INVALID, scene().shadows.depthFormat(),
                            SDL_GPU_SAMPLECOUNT_1, clamp};
        scene().recorder.begin(scene().shadows.pass(), format, Program::depth, scene().frame);
    }

    Matrix perspective(sol::optional<float> farPlane) const {
        const auto aspect = double(logicalWidth()) / logicalHeight();
        return reversedPerspective(view.fovy * DEG2RAD, aspect, farPlane ? 0.12 : 0.01,
                                   farPlane.value_or(1000));
    }

    void shoot(int pass, Matrix projection, Vector3 eyeOffset = {}) {
        const auto rotation = MatrixLookAt({}, view.target - view.position, view.up);
        auto format = scene().targets.format(scene().post.collectsLight());
        format.motion = format.motion && pass == 0 && scene().post.collectsFrames();
        format.focus = format.focus && pass == 0 && scene().post.target();
        format.albedo = format.albedo && pass == 0 && scene().post.collectsLight();
        scene().frame.linearTarget = format.color == lightFormat;
        if (pass == 0) scene().post.camera(view.position, scene().frame.sun, rotation, projection);
        depthScale = {projection.m14, projection.m10};
        scene().frame.eye = view.position;
        hang(scene().targets.reflected());
        clip = MatrixMultiply(rotation, projection);
        if (pass == 0) clip = cameraClip(clip, eyeOffset);
        start(pass, clip, view.position);
        const auto drawn = pass == 0 && scene().post.target() ? follow(clip, view.position, format.motion) : clip;
        scene().shadows.publish(scene().frame);
        scene().sky.publish(scene().frame);
        scene().windows.publish(scene().frame, scene().sky.current());
        if (pass == 0 && scene().post.collectsLight()) cloudOver();
        if (pass == 0 && scene().frame.reflectionPlane.y >= 0) scene().stamps.draw(scene().frame, bool(scene().lawn));
        auto* renderPass = scene().targets.begin(view.position, drawn, scene().post.target(), scene().post.extent(),
                                                 pass != 0, format);
        if (pass == 2 || pass == 3) clipStudio(renderPass);
        scene().recorder.begin(renderPass, format, Program::world, scene().frame);
    }

    // Tell the scene where the image of its mirror or of the water belongs.
    void hang(float state) {
        auto& frame = scene().frame;
        const bool drawing = state < 0;
        frame.reflectionPlane = {waterLevel, glass && !drawing ? 0 : state};
        frame.glass = {};
        if (!glass || state == 0) return;
        const float share = drawing ? 0 : state > 1 ? glass->strength : -glass->strength;
        frame.glass = {glass->plane(share, drawing), glass->opening()};
    }

    // Tell every surface what the last frame saw. To collect frames, also shift the picture by a part of a pixel.
    // Return the shifted clip matrix, which only draws. The game still projects points with the resting one.
    Matrix follow(const Matrix& clip, Vector3 origin, bool collects) {
        auto& frame = scene().frame;
        const auto last = seen.value_or(View{clip, origin, frame.time});
        const auto travel = origin - last.origin;
        if (!seen || Vector3Length(travel) > cut) scene().post.resetHistory();
        frame.previousView = MatrixToFloatV(MatrixMultiply(MatrixTranslate(travel.x, travel.y, travel.z), last.clip));
        frame.previousTime = last.time;
        seen = View{clip, origin, frame.time};
        remember(scene().post.echo());
        frame.jitter = collects ? scene().post.jitter() : Vector2{};
        if (!collects) return clip;
        frame.tracking = 1;
        const auto drawn = MatrixMultiply(clip, MatrixTranslate(frame.jitter.x, frame.jitter.y, 0));
        frame.viewProjection = MatrixToFloatV(drawn);
        return drawn;
    }

    // The sky moves on once in every frame, ahead of the scene that looks it up.
    void cloudOver() {
        auto& world = scene();
        world.billows.advance(world.frame, world.recorder.samplers.noise());
        world.billows.publish(world.frame);
        world.recorder.samplers.overcast(world.billows.pictures());
    }

    // Smooth surfaces of this frame mirror the picture of the last one.
    void remember(SDL_GPUTexture* echo) {
        if (!echo) return;
        scene().frame.mirrors = 1;
        scene().recorder.samplers.recall(echo);
    }

    void start(int pass, const Matrix& clip, Vector3 origin) {
        scene().frame.pass = pass;
        scene().frame.tracking = scene().frame.mirrors = 0;
        scene().frame.origin = origin;
        scene().frame.viewProjection = MatrixToFloatV(clip);
        scene().recorder.samplers.scene(scene().materials, scene().sky, scene().shadows, scene().targets,
                                        scene().lamps, pass == 1);
        scene().recorder.samplers.shine(scene().windows.texture(scene().sky.current()));
        scene().recorder.samplers.overcast(scene().billows.pictures());
        list.begin(clip, origin, pass == 1 ? DepthRange::standard : DepthRange::reversed);
    }

    struct View {
        Matrix clip;
        Vector3 origin;
        float time;
    };
    // Nobody travels farther within one frame, so the camera was set to another place.
    static constexpr float cut = 8.0f;

    static inline std::set<Renderer*> live;
    Scene& scene() { return resources.value(); }
    std::optional<Scene> resources;
    DrawList list, props;
    Troupe troupe;
    Movers movers;
    Vector3 stage{};
    bool gathering{};
    int segments{};
    bool nearLayer{};
    std::optional<int> cube, spot;
    PassHandle pass;
    std::vector<Placement> placements;
    Matrix transform{}, clip{};
    Camera3D view{};
    Vector2 depthScale{};
    std::optional<View> seen;
    std::optional<LookingGlass> glass;
    float waterLevel{};
};
} // namespace

void abandonFrame() {
    Renderer::release();
}
void endFrame() {
    flushInk();
    flushUploads();
}
void shutdown() {
    Renderer::release();
    shutdownInk();
    shutdownMeshes();
}
} // namespace rpc::gpu

void rpc::bindRenderer(sol::state& lua) {
    registerRenderer<gpu::Renderer>(lua);
}
