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
Matrix placement(float x, float y, float z, float yaw, float pitch, float roll) {
    auto model = MatrixMultiply(MatrixRotateZ(roll), MatrixRotateX(pitch));
    model = MatrixMultiply(model, MatrixRotateY(yaw));
    model.m12 = x;
    model.m13 = y;
    model.m14 = z;
    return model;
}

// Kilometres from the origin a float only resolves a quarter of a millimetre. That is too coarse for a
// direction between two close points, so take it from the exact numbers and put the target far away.
Camera3D aim(double x, double y, double z, double tx, double ty, double tz, float fov) {
    const auto narrow = [](double value) { return static_cast<float>(value); };
    const Vector3 eye{narrow(x), narrow(y), narrow(z)};
    const auto forward = Vector3Normalize({narrow(tx - x), narrow(ty - y), narrow(tz - z)});
    return {eye, eye + forward * 1000, {0, 1, 0}, fov, CAMERA_PERSPECTIVE};
}

class Renderer {
  public:
    // The loader returns the complete source of a shader by its file name.
    Renderer(int resolution, const std::function<std::string(const char*)>& source)
        : shadows(resolution), world(source("world.vs"), source("world.fs"), true),
          depth(source("world.vs"), source("depth.fs"), false),
          cover(source("world.vs"), source("cover.fs"), false),
          materials(source("screen.vs"), source("bake.fs")),
          sky(source("screen.vs"), source("skylight.fs")),
          glow(source("glow.vs"), source("glow.fs")), person(source("person.vs"), source("person.fs")),
          skin(LoadMaterialDefault()) {
        skin.shader = person.shader();
        joints = person.uniform("joints[0]");
        blend = person.uniform("blend");
        surface = person.uniform("surface");
        detail = person.uniform("detail");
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

    bool beginReflection(float height) { return reflection.begin(height); }
    void endReflection() {
        submit();
        glDisable(GL_CLIP_DISTANCE0);
        reflection.finish();
    }

    bool effects(const std::string& fragment) { return post.setup(fragment); }
    void sight(float meters) { frame.fogDistance = meters; }
    bool beginEffects(float motion, float blur, float focus, int rays, float dt) {
        return post.begin(motion, blur, focus, rays, dt);
    }
    void endEffects() { post.finish(); }

    void atmosphere(float x, float y, float z, float lampsOn, float clouds, float rain, float fog, float wetness) {
        frame.skySun = {x, y, z, lampsOn};
        frame.weather = {clouds, rain, fog, wetness};
    }

    // Submit every fixed lamp once per frame, in any number. Lamps in the open carry farther and show a halo.
    void light(float x, float y, float z, float radius, uint32_t rgb, float intensity, sol::optional<bool> open) {
        shine({x, y, z}, radius, rgb, intensity, open.value_or(false) ? rpc::Mount::open : rpc::Mount::room);
    }

    // The same for a lamp on the move, such as the light in front of a car.
    void movingLight(float x, float y, float z, float radius, uint32_t rgb, float intensity) {
        shine({x, y, z}, radius, rgb, intensity, rpc::Mount::moving);
    }

    // Choose among the submitted lamps for a player at this point. All passes of the frame share them.
    void illuminate(float x, float y, float z) { lamps.publish({x, y, z}); }
    void lampShadows(bool enabled) { lamps.shadows().enable(enabled); }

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
        glow.draw(lamps.count());
    }

    void contact(float ax, float ay, float az, float bx, float by, float bz) {
        if (segments >= rpc::contactLimit) return;
        frame.contact[2 * segments] = {ax, ay, az, 0};
        frame.contact[2 * segments + 1] = {bx, by, bz, 0};
        ++segments;
    }

    void begin(double x, double y, double z, double tx, double ty, double tz, float fov, uint32_t sky,
               uint32_t horizon, float seconds, sol::optional<float> farPlane, sol::optional<float> centerX) {
        view = aim(x, y, z, tx, ty, tz, fov);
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
                sol::optional<bool> shadow) {
        post.resetHistory();
        view = {{0, target, -distance}, {0, target, 0}, {0, 1, 0}, fov, CAMERA_PERSPECTIVE};
        BeginMode3D(view);
        auto projection = rlGetMatrixProjection();
        projection.m8 = 1 - 2 * centerX / GetScreenWidth();
        projection.m9 = 2 * centerY / GetScreenHeight() - 1;
        rlSetMatrixProjection(projection);
        shoot(shadow.value_or(false) ? 3 : 2);
    }

    void pose(rpc::Pose& pose, float x, float y, float z, float yaw, float first, float second, float third,
              float fourth, sol::optional<float> scale) {
        submit();
        const auto size = scale.value_or(1.0f);
        transform = MatrixMultiply(MatrixScale(size, size, size), MatrixRotateY(yaw));
        transform.m12 = x - frame.origin.x;
        transform.m13 = y - frame.origin.y;
        transform.m14 = z - frame.origin.z;
        rlEnableShader(person.shader().id);
        const Vector4 weights{first, second, third, fourth};
        rlSetUniform(blend, &weights, SHADER_UNIFORM_VEC4, 1);
        pose.upload(joints);
    }

    void part(const rpc::SkinMesh& mesh, const rpc::Surface& texture, int kind, uint32_t tint,
              uint32_t accent, float variant, bool translucent) {
        if (translucent && scenery == &depth) return;
        setSurface(kind);
        auto layer = ColorNormalize(rpc::color(accent));
        layer.w = variant;
        SetShaderValue(skin.shader, detail, &layer, SHADER_UNIFORM_VEC4);
        auto& diffuse = skin.maps[MATERIAL_MAP_DIFFUSE];
        const auto previous = diffuse;
        diffuse.texture = texture.texture();
        diffuse.color = rpc::color(tint);
        rlDisableBackfaceCulling();
        if (translucent) rlDisableDepthMask();
        DrawMesh(mesh.mesh(), skin, transform);
        if (translucent) rlEnableDepthMask();
        rlEnableBackfaceCulling();
        diffuse = previous;
    }

    void draw(const rpc::Geometry& geometry, float x, float y, float z, float yaw, float pitch, float roll) {
        list.add(geometry, placement(x, y, z, yaw, pitch, roll));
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

    void objects(rpc::StaticModel& asset, int level, sol::stack_table values, sol::optional<bool> tilted) {
        rpc::readPlacements(values, tilted.value_or(false), placements);
        list.add(asset, level, placements);
    }

    // Draw the collected scenery now, for example before text that blends over it.
    void submit() { list.submit(*scenery); }

    void finish() {
        submit();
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
    void shine(Vector3 position, float radius, uint32_t rgb, float intensity, rpc::Mount mount) {
        if (radius <= 0 || intensity <= 0) return;
        lamps.add({position, radius, rpc::adapted(rpc::linear(rpc::color(rgb))) * intensity, mount});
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
    int joints, blend, surface, detail, currentSurface = 0;
    int segments = 0;
    std::optional<int> cube;
    std::vector<rpc::Placement> placements;
    Matrix transform{};
    Camera3D view{};
    const rpc::SceneryProgram* scenery = &world;
};
} // namespace

void rpc::bindRenderer(sol::state& lua) {
    lua.new_usertype<StaticModel>("StaticModel", sol::constructors<StaticModel(const std::string&)>(),
                                  "release", &StaticModel::release);
    auto renderer = lua.new_usertype<Renderer>("Renderer", sol::factories([](int size, sol::function source) {
        return std::make_unique<Renderer>(size, [&](const char* name) { return source(name).get<std::string>(); });
    }));
    renderer.set_function("beginShadow", &Renderer::beginShadow);
    renderer.set_function("beginLayer", &Renderer::beginLayer);
    renderer.set_function("endShadow", &Renderer::endShadow);
    renderer.set_function("beginCover", &Renderer::beginCover);
    renderer.set_function("endCover", &Renderer::endCover);
    renderer.set_function("bakeSky", &Renderer::bakeSky);
    renderer.set_function("effects", &Renderer::effects);
    renderer.set_function("sight", &Renderer::sight);
    renderer.set_function("beginEffects", &Renderer::beginEffects);
    renderer.set_function("endEffects", &Renderer::endEffects);
    renderer.set_function("begin", &Renderer::begin);
    renderer.set_function("studio", &Renderer::studio);
    renderer.set_function("pose", &Renderer::pose);
    renderer.set_function("part", &Renderer::part);
    renderer.set_function("light", &Renderer::light);
    renderer.set_function("movingLight", &Renderer::movingLight);
    renderer.set_function("illuminate", &Renderer::illuminate);
    renderer.set_function("lampShadows", &Renderer::lampShadows);
    renderer.set_function("grain", &Renderer::grain);
    renderer.set_function("beginLamp", &Renderer::beginLamp);
    renderer.set_function("endLamp", &Renderer::endLamp);
    renderer.set_function("halos", &Renderer::halos);
    renderer.set_function("contact", &Renderer::contact);
    renderer.set_function("atmosphere", &Renderer::atmosphere);
    renderer.set_function("beginReflection", &Renderer::beginReflection);
    renderer.set_function("endReflection", &Renderer::endReflection);
    renderer.set_function("particles", &Renderer::particles);
    renderer.set_function("draw", &Renderer::draw);
    renderer.set_function("attach", &Renderer::attach);
    renderer.set_function("objects", &Renderer::objects);
    renderer.set_function("submit", &Renderer::submit);
    renderer.set_function("finish", &Renderer::finish);
    renderer.set_function("project", &Renderer::project);
}
