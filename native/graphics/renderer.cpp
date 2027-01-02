#include "camera.hpp"
#include "renderer_binding.hpp"
#include "color.hpp"
#include "draw_list.hpp"
#include "geometry.hpp"
#include "placements.hpp"
#include "halos.hpp"
#include "lamps.hpp"
#include "materials.hpp"
#include "modules.hpp"
#include "noise.hpp"
#include "postprocess.hpp"
#include "reflection.hpp"
#include "rig.hpp"
#include "shadows.hpp"
#include "skylight.hpp"

#include <sol/sol.hpp>

#include <functional>
#include <memory>
#include <optional>
#include <stdexcept>
#include <tuple>
#include <utility>
#include <vector>

namespace {
using rpc::placement;
using rpc::aim;

class Renderer {
  public:
    // The loader returns the complete source of a shader by its file name.
    Renderer(int resolution, const std::function<std::string(const char*)>& source, rpc::LoadingFrame)
        : shadows(resolution), world(source("world.vs"), source("world.fs"), true),
          depth(source("caster.vs"), source("depth.fs"), false),
          cover(source("caster.vs"), source("cover.fs"), false),
          materials(source("screen.vs"), source("bake.fs")),
          sky(source("screen.vs"), source("skylight.fs")),
          glow(source("glow.vs"), source("glow.fs")), person(source("person.vs"), source("person.fs")),
          post(source("proof.fs")),
          skin(LoadMaterialDefault()) {
        skin.shader = person.shader();
        joints = person.uniform("joints[0]");
        blend = person.uniform("blend");
        soak = person.uniform("soak");
        surface = person.uniform("surface");
        detail = person.uniform("detail");
        fabricMotion = person.uniform("fabricMotion");
        zones = person.uniform("zones[0]");
        const auto white = rlGetTextureIdDefault();
        rpc::bindTexture(rpc::objectNormalUnit, GL_TEXTURE_2D, white);
        rpc::bindTexture(rpc::objectFinishUnit, GL_TEXTURE_2D, white);
        rpc::bindTexture(rpc::fabricUnit, GL_TEXTURE_2D, white);
        rpc::bindTexture(rpc::noiseUnit, GL_TEXTURE_2D, noise.id());
        reflection.publish(frame);
        sky.publish(frame);
        materials.bake(512);
    }

    Renderer(const Renderer&) = delete;
    Renderer& operator=(const Renderer&) = delete;
    // The program owns the shader, the material only borrows it.
    ~Renderer() { MemFree(skin.maps); }

    // The studio lights a single person with a fixed camera around the origin.
    void beginShadow(float x, float z, float sx, float sy, float sz, float span, sol::optional<float> height,
                     sol::optional<float> range) {
        const Vector3 focus{x, height.value_or(0), z};
        frame.sun = Vector3Normalize({sx, sy, sz});
        shadows.begin(0, focus, frame.sun, span, range ? 80 - *range : 0.05f, range ? 80 + *range : 4000);
        cast(0);
    }

    // Layer zero follows the camera in every frame. The wider ones stay valid until they are drawn again.
    void beginLayer(int layer, float x, float y, float z, float sx, float sy, float sz, float span) {
        if (layer < 0 || layer >= rpc::cascadeCount) throw std::out_of_range("Unknown shadow layer");
        frame.sun = Vector3Normalize({sx, sy, sz});
        shadows.follow(layer, {x, y, z}, frame.sun, span, 100 + 2 * span);
        cast(layer);
    }

    void endShadow() {
        submit();
        rpc::Shadows::finish();
        scenery = &world;
    }

    // Collect the scenery from above, then estimate the visible sky over the following frames.
    void beginCover(float x, float y, float z) {
        const auto clip = sky.begin({x, y, z});
        scenery = &cover;
        start(1, clip, sky.origin());
    }

    void endCover() {
        submit();
        sky.finish();
        scenery = &world;
    }

    void bakeSky() { sky.advance(); }
    // Sky slices still to bake, lamps without a depth cube and no count of uploads in the reference.
    std::tuple<int, int, double> workload() { return {sky.remaining(), lamps.shadows().waiting(), 0}; }

    bool beginReflection(float height, int width) { return reflection.begin(height, width); }
    // The reference keeps the painted surface of mirrors.
    bool beginGlass(const rpc::LookingGlass&, double, double, double, double, double, double, float, int,
                    float, sol::optional<float>, float) {
        return false;
    }
    void endReflection() {
        submit();
        list.glaze(world);
        glDisable(GL_CLIP_DISTANCE0);
        reflection.finish();
    }

    bool effects(const std::string& fragment, rpc::LoadingFrame) { return post.setup(fragment); }
    // The reference draws display values only. It shows the surface effects without the film.
    void film(const rpc::FilmSettings& settings, rpc::LoadingFrame) {
        frame.emission = settings.emission;
        frame.polish = settings.polish;
        frame.relief = settings.relief;
        frame.skinDepth = settings.scatter;
        frame.cloudShade = settings.cloudShade();
    }
    // The film and the choice of edges need the passes of SDL GPU. The reference always filters with FXAA.
    void antialias(int, rpc::LoadingFrame, sol::optional<float>) {}
    void resolution(float) {}
    void grade(const rpc::Look&) {}
    void beam(const rpc::Beam&) {}
    void skyline(const std::vector<rpc::DistantLamp>&) {}
    void steam(const std::vector<rpc::Plume>&) {}
    void mark(const rpc::Mark&) {}
    void puff(const rpc::Puff&) {}
    void tread(const rpc::Tread&) {}
    void ripple(const rpc::Ripple&) {}
    void portraits(const std::vector<const rpc::Geometry*>&) {}
    void showLawn(bool) {}
    void runoff() {}
    void lawn(float, float, std::span<const Vector4>) {}
    void trance(const rpc::Trance& seen) { post.trance(seen); }
    void aperture(float radius) { post.aperture(radius); }
    // The reference has to be content with a ray through the world, see photos/focus.lua.
    void aimRange(float, float) {}
    std::optional<float> range() { return {}; }
    void develop(const rpc::Plate&, const rpc::Proof& proof) { post.develop(proof); }
    void sight(float meters) { frame.fogDistance = meters; }
    bool beginEffects(float motion, float blur, float focus, int rays, float dt) {
        return post.begin(motion, blur, focus, rays, dt);
    }
    void endEffects() { post.finish(); }

    void atmosphere(float x, float y, float z, float lampsOn, float clouds, float rain, float fog, float wetness,
                    sol::optional<float> storm) {
        frame.setSun({x, y, z, lampsOn});
        frame.setWeather({clouds, rain, fog, wetness}, storm.value_or(0));
    }
    void fronts(const Vector4& between, float thunder, std::span<const float> numbers, bool shown) {
        frame.setFronts(between, thunder, numbers, shown);
    }
    void moon(float x, float y, float z, float light, float milky) {
        frame.moon = {x, y, z, light};
        frame.milky = milky;
    }
    void rainbow(float strength) { frame.rainbow = strength; }
    void snow(float depth) { frame.snow = depth; }
    void mood(const Vector4& glow, const Vector4& after, float ripples) { frame.setMood(glow, after, ripples); }
    // The reference shows the sky on a hot road, but its lens does not bend the picture.
    void heat(float strength, float ground, const std::vector<rpc::HotAir>&) { frame.heat = {strength, ground}; }
    void lightning(float x, float z, float light) { frame.storm = {x, z, light, frame.storm.w}; }

    // Lamps in the open carry farther and show a halo.
    void light(float x, float y, float z, float radius, uint32_t rgb, float intensity, sol::optional<bool> open) {
        shine({x, y, z}, radius, rgb, intensity, open.value_or(false) ? rpc::Mount::open : rpc::Mount::room);
    }

    // The same for a lamp on the move, such as the light in front of a car.
    void movingLight(float x, float y, float z, float radius, uint32_t rgb, float intensity) {
        shine({x, y, z}, radius, rgb, intensity, rpc::Mount::moving);
    }

    void spotLight(Vector3 position, float range, const rpc::Cone& cone, uint32_t rgb, float intensity) {
        shine(position, range, rgb, intensity, rpc::Mount::moving, cone);
    }
    // The reference ends their light at the first wall instead of drawing shadows.
    std::tuple<float, float, float, float, float> beginSpot(int) { return {}; }
    int endSpot() { return 0; }
    // Here lamps throw the shadows of their surroundings only.
    bool beginMovers(float, float, float, float) { return false; }
    void endMovers() {}
    void castMovers() {}

    // Choose among the submitted lamps for a player at this point. All passes of the frame share them.
    void illuminate(float x, float y, float z) { lamps.publish({x, y, z}); }
    void slab(rpc::Slab slab) { lamps.add(std::move(slab)); }
    void saveFixtures() { lamps.saveFixtures(); }
    void useFixtures() { lamps.useFixtures(); }
    void shadowSize(int size) { shadows.resize(size); }
    void lampShadows(bool enabled, sol::optional<int>, sol::optional<bool>) { lamps.shadows().enable(enabled); }

    // Texels per side of the generated materials.
    void grain(int texels) { materials.bake(texels); }

    // Collect the scenery around the lamp that needs a new depth cube. A reach of zero means there is none.
    std::tuple<float, float, float, float> beginLamp() {
        cube = lamps.stale();
        if (!cube) return {0, 0, 0, 0};
        const auto at = lamps.shadows().place(*cube).lamp;
        const float reach = lamps.reach(*cube);
        scenery = &depth;
        list.begin(MatrixOrtho(-reach, reach, -reach, reach, -reach, reach), at);
        return {at.x, at.y, at.z, reach};
    }

    void endLamp() {
        auto& shadows = lamps.shadows();
        frame.origin = shadows.place(*cube).lamp;
        frame.pass = 1;
        for (int face = 0; face < rpc::LampShadows::faces; ++face) {
            const auto clip = rpc::LampShadows::clip(face);
            frame.viewProjection = MatrixToFloatV(clip);
            block.upload(frame);
            shadows.begin(*cube, face);
            list.draw(depth, rpc::Frustum(clip));
        }
        shadows.finish(*cube, GetTime());
        list.clear();
        scenery = &world;
    }

    void halos() {
        submit();
        list.glaze(world);
        glow.draw(lamps.count());
    }

    void contact(float ax, float ay, float az, float bx, float by, float bz) {
        if (segments >= rpc::contactLimit) return;
        frame.contact[2 * segments] = {ax, ay, az, 0};
        frame.contact[2 * segments + 1] = {bx, by, bz, 0};
        ++segments;
    }

    void begin(double x, double y, double z, double tx, double ty, double tz, float fov, uint32_t sky,
               uint32_t horizon, float seconds, sol::optional<float> farPlane, sol::optional<float> centerX,
               sol::optional<sol::table> photo) {
        view = aim(x, y, z, tx, ty, tz, fov, photo ? photo->get_or("roll", 0.0f) : 0.0f);
        ClearBackground(rpc::color(horizon));
        DrawRectangleGradientV(0, 0, GetScreenWidth(), GetScreenHeight(), rpc::color(sky),
                               rpc::color(horizon));
        const auto nearClip = rlGetCullDistanceNear(), farClip = rlGetCullDistanceFar();
        if (farPlane) rlSetClipPlanes(0.12, *farPlane);
        BeginMode3D(view);
        if (farPlane) rlSetClipPlanes(nearClip, farClip);
        if (centerX) {
            auto projection = rlGetMatrixProjection();
            projection.m8 = 1 - 2 * *centerX / GetScreenWidth();
            rlSetMatrixProjection(projection);
        }
        post.camera(view.position, frame.sun);
        frame.time = seconds;
        frame.contactCount = std::exchange(segments, 0);
        reflection.publish(frame);
        if (reflection.active()) glEnable(GL_CLIP_DISTANCE0);
        shoot(0);
    }

    void studio(float distance, float target, float fov, float centerX, float centerY,
                sol::optional<bool> shadow, sol::optional<float> pitch) {
        post.resetHistory();
        const float tilt = pitch.value_or(0);
        view = {{0, target - distance * std::sin(tilt), -distance * std::cos(tilt)},
                {0, target, 0},
                {0, 1, 0},
                fov,
                CAMERA_PERSPECTIVE};
        BeginMode3D(view);
        auto projection = rlGetMatrixProjection();
        projection.m8 = 1 - 2 * centerX / GetScreenWidth();
        projection.m9 = 2 * centerY / GetScreenHeight() - 1;
        rlSetMatrixProjection(projection);
        shoot(shadow.value_or(false) ? 3 : 2);
    }

    void pose(rpc::Pose& pose, float x, float y, float z, float yaw, float first, float second, float third,
              float fourth, sol::optional<float> scale, sol::optional<float> wetness, sol::optional<bool> owner) {
        submit();
        const auto size = scale.value_or(1.0f);
        transform = MatrixMultiply(MatrixScale(size, size, size), MatrixRotateY(yaw));
        transform.m12 = x - frame.origin.x;
        transform.m13 = y - frame.origin.y;
        transform.m14 = z - frame.origin.z;
        rlEnableShader(person.shader().id);
        const Vector4 weights{first, second, third, fourth};
        rlSetUniform(blend, &weights, SHADER_UNIFORM_VEC4, 1);
        const auto wet = wetness.value_or(0.0f);
        rlSetUniform(soak, &wet, SHADER_UNIFORM_FLOAT, 1);
        pose.upload(joints);
        // Keep ordinary colour blending. Only the visible owner clears alpha for the lens.
        if (owner.value_or(false) && post.defocus()) {
            glBlendFuncSeparate(GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA, GL_ZERO, GL_ONE_MINUS_SRC_ALPHA);
            markingOwner = true;
        }
    }

    void part(const rpc::SkinMesh& mesh, const rpc::Surface& texture, int kind, uint32_t tint,
              Vector4 layer, bool translucent, const rpc::Fabric& fabric = {}, const rpc::SkinZones& tailored = {}, bool = false) {
        const bool openwork = kind == 15 && translucent;
        if (translucent && !openwork && scenery == &depth) return;
        setSurface(kind);
        SetShaderValue(skin.shader, detail, &layer, SHADER_UNIFORM_VEC4);
        if (kind == 15 || kind == 4) SetShaderValue(skin.shader, fabricMotion, &fabric.motion, SHADER_UNIFORM_VEC3);
        if (kind == 15 || kind == 1) SetShaderValueV(skin.shader, zones, tailored.data(), SHADER_UNIFORM_VEC4,
                                                      static_cast<int>(tailored.size()));
        auto& diffuse = skin.maps[MATERIAL_MAP_DIFFUSE];
        const auto previous = diffuse;
        diffuse.texture = texture.texture();
        if (const auto sheet = texture.patternMap()) rpc::bindTexture(rpc::fabricUnit, GL_TEXTURE_2D, sheet);
        diffuse.color = rpc::color(tint);
        if (openwork && scenery != &depth) {
            rlEnableBackfaceCulling();
            rlSetCullFace(RL_CULL_FACE_FRONT);
            DrawMesh(mesh.mesh(), skin, transform);
            rlSetCullFace(RL_CULL_FACE_BACK);
            DrawMesh(mesh.mesh(), skin, transform);
        } else {
            rlDisableBackfaceCulling();
            if (translucent && !openwork) rlDisableDepthMask();
            DrawMesh(mesh.mesh(), skin, transform);
            if (translucent && !openwork) rlEnableDepthMask();
            rlEnableBackfaceCulling();
        }
        diffuse = previous;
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
        if (!geometry.mesh().vboId) return;
        const auto local = MatrixMultiply(placement(x, y, z, yaw, pitch, roll), pose.matrix(joint));
        setSurface(0);
        DrawMesh(geometry.mesh(), skin, MatrixMultiply(local, transform));
    }

    void particles(const rpc::Geometry& geometry) {
        if (!geometry.mesh().vboId) return;
        submit();
        rlDisableBackfaceCulling();
        rlDisableDepthMask();
        rpc::bindTexture(0, GL_TEXTURE_2D, rlGetTextureIdDefault());
        glUseProgram(world.shader().id);
        glUniform1i(world.surface, 13);
        glBindVertexArray(geometry.mesh().vaoId);
        glDrawArrays(GL_TRIANGLES, 0, geometry.mesh().vertexCount);
        glBindVertexArray(0);
        glUseProgram(0);
        rlEnableDepthMask();
        rlEnableBackfaceCulling();
    }

    void group(rpc::StaticModel& asset, const rpc::ObjectGroups::Batch& batch) {
        list.add(asset, batch.level, batch.placements, scenery->textured, batch.masks);
    }

    void objects(rpc::StaticModel& asset, int level, sol::stack_table values, sol::optional<bool> tilted) {
        rpc::readPlacements(values, tilted.value_or(false), placements);
        list.add(asset, level, placements, scenery->textured);
    }

    // Draw the collected scenery now, for example before text that blends over it.
    void submit() {
        if (markingOwner) {
            glBlendFunc(GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA);
            markingOwner = false;
        }
        list.submit(*scenery);
    }

    void finish() {
        submit();
        list.glaze(world);
        EndMode3D();
    }

    std::tuple<float, float, float> project(float x, float y, float z) const {
        const Vector3 point{x, y, z};
        const auto forward = Vector3Normalize(view.target - view.position);
        const auto distance = Vector3DotProduct(point - view.position, forward);
        if (distance <= 0.01f) return {0, 0, distance};
        const auto pixel = GetWorldToScreen(point, view);
        return {pixel.x, pixel.y, distance};
    }

  private:
    void shine(Vector3 position, float radius, uint32_t rgb, float intensity, rpc::Mount mount,
               std::optional<rpc::Cone> cone = {}) {
        if (radius <= 0 || intensity <= 0) return;
        lamps.add({position, radius, rpc::Lamps::color(rgb, cone) * intensity, mount, cone});
    }

    void cast(int layer) {
        scenery = &depth;
        start(1, shadows.clip(layer), shadows.origin(layer));
    }

    // Start a colour pass from raylib's camera, but keep positions relative to the eye.
    void shoot(int pass) {
        const auto rotation = MatrixLookAt({}, view.target - view.position, view.up);
        frame.eye = view.position;
        start(pass, MatrixMultiply(rotation, rlGetMatrixProjection()), view.position);
    }

    void start(int pass, const Matrix& clip, Vector3 origin) {
        frame.pass = pass;
        frame.origin = origin;
        frame.viewProjection = MatrixToFloatV(clip);
        if (scenery == &world) {
            shadows.publish(frame);
            sky.publish(frame);
        }
        block.upload(frame);
        list.begin(clip, origin);
    }

    void setSurface(int value) {
        if (value == currentSurface) return;
        SetShaderValue(skin.shader, surface, &value, SHADER_UNIFORM_INT);
        currentSurface = value;
    }

    rpc::Frame frame{};
    rpc::FrameBlock block;
    rpc::Noise noise;
    rpc::Shadows shadows;
    rpc::SceneryProgram world, depth, cover;
    rpc::Materials materials;
    rpc::Skylight sky;
    rpc::Lamps lamps;
    rpc::Halos glow;
    rpc::Program person;
    rpc::DrawList list;
    rpc::PostProcess post;
    rpc::Reflection reflection;
    Material skin;
    int joints, blend, soak, surface, detail, fabricMotion, zones, currentSurface = 0;
    bool markingOwner = false;
    int segments = 0;
    std::optional<int> cube;
    std::vector<rpc::Placement> placements;
    Matrix transform{};
    Camera3D view{};
    const rpc::SceneryProgram* scenery = &world;
};
} // namespace

void rpc::bindRenderer(sol::state& lua) { registerRenderer<Renderer>(lua); }
