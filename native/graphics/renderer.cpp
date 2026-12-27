#include "color.hpp"
#include "geometry.hpp"
#include "objects.hpp"
#include "postprocess.hpp"
#include "reflection.hpp"
#include "rig.hpp"
#include "modules.hpp"

#include <raymath.h>
#include <rlgl.h>
#include <sol/sol.hpp>

#include <array>
#include <stdexcept>
#include <tuple>

namespace {
Matrix placement(float x, float y, float z, float yaw, float pitch, float roll) {
    auto model = MatrixMultiply(MatrixRotateZ(roll), MatrixRotateX(pitch));
    model = MatrixMultiply(model, MatrixRotateY(yaw));
    model.m12 = x;
    model.m13 = y;
    model.m14 = z;
    return model;
}

RenderTexture makeDepthBuffer(int size) {
    RenderTexture buffer{};
    buffer.id = rlLoadFramebuffer();
    buffer.texture.width = buffer.texture.height = size;
    rlEnableFramebuffer(buffer.id);
    buffer.depth.id = rlLoadTextureDepth(size, size, false);
    buffer.depth.width = buffer.depth.height = size;
    rlFramebufferAttach(buffer.id, buffer.depth.id, RL_ATTACHMENT_DEPTH, RL_ATTACHMENT_TEXTURE2D, 0);
    const bool ready = rlFramebufferComplete(buffer.id);
    rlDisableFramebuffer();
    if (!ready) {
        rlUnloadFramebuffer(buffer.id);
        throw std::runtime_error("Shadow framebuffer not available");
    }
    return buffer;
}

class Renderer {
  public:
    Renderer(int resolution, const std::string& vertex, const std::string& fragment)
        : depth(makeDepthBuffer(resolution)), plain(LoadMaterialDefault()), lit(LoadMaterialDefault()) {
        lit.shader = LoadShaderFromMemory(vertex.c_str(), fragment.c_str());
        if (lit.shader.id == rlGetShaderIdDefault()) {
            throw std::runtime_error("World shader failed to compile");
        }
        lightMatrix = GetShaderLocation(lit.shader, "lightMatrix");
        shadowMap = GetShaderLocation(lit.shader, "shadowMap");
        reflection.setup(lit.shader);
        eye = GetShaderLocation(lit.shader, "eye");
        sun = GetShaderLocation(lit.shader, "sun");
        skySun = GetShaderLocation(lit.shader, "skySun");
        weather = GetShaderLocation(lit.shader, "weather");
        fogDistance = GetShaderLocation(lit.shader, "fogDistance");
        time = GetShaderLocation(lit.shader, "time");
        lampSlots = GetShaderLocation(lit.shader, "lamp[0]");
        lampColors = GetShaderLocation(lit.shader, "radiance[0]");
        lampCount = GetShaderLocation(lit.shader, "lampCount");
        contacts = GetShaderLocation(lit.shader, "contact[0]");
        contactCount = GetShaderLocation(lit.shader, "contactCount");
        joints = GetShaderLocation(lit.shader, "joints[0]");
        blend = GetShaderLocation(lit.shader, "blend");
        surface = GetShaderLocation(lit.shader, "surface");
        detail = GetShaderLocation(lit.shader, "detail");
        pass = GetShaderLocation(lit.shader, "pass");
        lit.shader.locs[SHADER_LOC_VERTEX_INSTANCETRANSFORM] = GetShaderLocationAttrib(lit.shader, "deltaA");
    }

    Renderer(const Renderer&) = delete;
    Renderer& operator=(const Renderer&) = delete;
    ~Renderer() {
        UnloadMaterial(plain);
        UnloadMaterial(lit);
        rlUnloadFramebuffer(depth.id);
    }

    void beginShadow(float x, float z, float sx, float sy, float sz, float span, sol::optional<float> height,
                     sol::optional<float> depthRange) {
        direction = Vector3Normalize({sx, sy, sz});
        Vector3 focus{x, height.value_or(0), z};
        const Camera3D light{focus + direction * 80, focus, {0, 1, 0}, span, CAMERA_ORTHOGRAPHIC};
        BeginTextureMode(depth);
        ClearBackground(WHITE);
        BeginMode3D(light);
        if (depthRange) {
            const double half = span * 0.5;
            rlSetMatrixProjection(MatrixOrtho(-half, half, -half, half, 80 - *depthRange, 80 + *depthRange));
        }
        lightSpace = MatrixMultiply(rlGetMatrixModelview(), rlGetMatrixProjection());
        shadowPass = true;
        setPass(1);
    }

    void endShadow() {
        EndMode3D();
        EndTextureMode();
        shadowPass = false;
    }

    bool beginReflection(float height) { return reflection.begin(height); }
    void endReflection() { reflection.finish(); }

    bool effects(const std::string& fragment) { return post.setup(fragment); }
    void sight(float meters) { SetShaderValue(lit.shader, fogDistance, &meters, SHADER_UNIFORM_FLOAT); }
    bool beginEffects(float motion, float blur, float focus, int rays, float dt) {
        return post.begin(motion, blur, focus, rays, dt);
    }
    void endEffects() { post.finish(); }

    void atmosphere(float x, float y, float z, float lampsOn, float clouds, float rain, float fog, float wetness) {
        const Vector4 solar{x, y, z, lampsOn};
        const Vector4 conditions{clouds, rain, fog, wetness};
        SetShaderValue(lit.shader, skySun, &solar, SHADER_UNIFORM_VEC4);
        SetShaderValue(lit.shader, weather, &conditions, SHADER_UNIFORM_VEC4);
    }

    void light(float x, float y, float z, float radius, uint32_t rgb, float intensity) {
        if (count >= static_cast<int>(lamps.size()) || radius <= 0) return;
        const auto color = ColorNormalize(rpc::color(rgb));
        lamps[count] = {x, y, z, 1 / (radius * radius)};
        colors[count] = {color.x * intensity, color.y * intensity, color.z * intensity};
        ++count;
    }

    void contact(float ax, float ay, float az, float bx, float by, float bz) {
        if (segments >= static_cast<int>(points.size() / 2)) return;
        points[2 * segments] = {ax, ay, az};
        points[2 * segments + 1] = {bx, by, bz};
        ++segments;
    }

    void begin(float x, float y, float z, float tx, float ty, float tz, float fov, uint32_t sky,
               uint32_t horizon, float seconds, sol::optional<float> farPlane, sol::optional<float> centerX) {
        view = {{x, y, z}, {tx, ty, tz}, {0, 1, 0}, fov, CAMERA_PERSPECTIVE};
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
        post.camera(view.position, direction);
        setPass(0);
        SetShaderValue(lit.shader, eye, &view.position, SHADER_UNIFORM_VEC3);
        SetShaderValue(lit.shader, sun, &direction, SHADER_UNIFORM_VEC3);
        SetShaderValue(lit.shader, time, &seconds, SHADER_UNIFORM_FLOAT);
        SetShaderValue(lit.shader, lampCount, &count, SHADER_UNIFORM_INT);
        if (count > 0) {
            SetShaderValueV(lit.shader, lampSlots, lamps.data(), SHADER_UNIFORM_VEC4, count);
            SetShaderValueV(lit.shader, lampColors, colors.data(), SHADER_UNIFORM_VEC3, count);
            count = 0;
        }
        SetShaderValue(lit.shader, contactCount, &segments, SHADER_UNIFORM_INT);
        if (segments) {
            SetShaderValueV(lit.shader, contacts, points.data(), SHADER_UNIFORM_VEC3, 2 * segments);
            segments = 0;
        }
        reflection.bind(lit.shader);
        bindShadow();
    }

    void studio(float distance, float target, float fov, float centerX, float centerY,
                sol::optional<bool> shadows) {
        post.resetHistory();
        view = {{0, target, -distance}, {0, target, 0}, {0, 1, 0}, fov, CAMERA_PERSPECTIVE};
        BeginMode3D(view);
        auto projection = rlGetMatrixProjection();
        projection.m8 = 1 - 2 * centerX / GetScreenWidth();
        projection.m9 = 2 * centerY / GetScreenHeight() - 1;
        rlSetMatrixProjection(projection);
        setPass(shadows.value_or(false) ? 3 : 2);
        SetShaderValue(lit.shader, eye, &view.position, SHADER_UNIFORM_VEC3);
        if (shadows.value_or(false)) bindShadow();
    }

    void pose(rpc::Pose& pose, float x, float y, float z, float yaw, float first, float second, float third,
              float fourth, sol::optional<float> scale) {
        const auto size = scale.value_or(1.0f);
        transform = MatrixMultiply(MatrixScale(size, size, size), MatrixRotateY(yaw));
        transform.m12 = x;
        transform.m13 = y;
        transform.m14 = z;
        rlEnableShader(lit.shader.id);
        const Vector4 weights{first, second, third, fourth};
        rlSetUniform(blend, &weights, SHADER_UNIFORM_VEC4, 1);
        pose.upload(joints);
    }

    void part(const rpc::SkinMesh& mesh, const rpc::Surface& texture, int kind, uint32_t tint,
              uint32_t accent, float variant, bool translucent) {
        if (translucent && shadowPass) return;
        setSurface(kind);
        auto layer = ColorNormalize(rpc::color(accent));
        layer.w = variant;
        SetShaderValue(lit.shader, detail, &layer, SHADER_UNIFORM_VEC4);
        auto& diffuse = lit.maps[MATERIAL_MAP_DIFFUSE];
        const auto previous = diffuse;
        diffuse.texture = texture.texture();
        diffuse.color = rpc::color(tint);
        rlDisableBackfaceCulling();
        if (translucent) rlDisableDepthMask();
        DrawMesh(mesh.mesh(), lit, transform);
        if (translucent) rlEnableDepthMask();
        rlEnableBackfaceCulling();
        diffuse = previous;
    }

    void draw(const rpc::Geometry& geometry, float x, float y, float z, float yaw, float pitch, float roll) {
        drawGeometry(geometry, placement(x, y, z, yaw, pitch, roll));
    }

    // Rigid props follow the same joint matrices and actor transform as the skinned mesh.
    void attach(const rpc::Geometry& geometry, rpc::Pose& pose, const std::string& joint, float x, float y,
                float z, float yaw, float pitch, float roll) {
        const auto local = MatrixMultiply(placement(x, y, z, yaw, pitch, roll), pose.matrix(joint));
        drawGeometry(geometry, MatrixMultiply(local, transform));
    }

    void particles(const rpc::Geometry& geometry) {
        if (!geometry.mesh().vboId || shadowPass) return;
        setSurface(13);
        rlDisableBackfaceCulling();
        rlDisableDepthMask();
        DrawMesh(geometry.mesh(), lit, MatrixIdentity());
        rlEnableDepthMask();
        rlEnableBackfaceCulling();
    }

    void objects(rpc::StaticModel& asset, int level, sol::stack_table values) {
        const auto count = values.size();
        if (!count || count % 5) throw std::invalid_argument("Expected x, y, z, yaw, scale per object");
        std::vector<Matrix> transforms;
        transforms.reserve(count / 5);
        for (size_t i = 1; i < count; i += 5) {
            const auto scale = values.raw_get<float>(i + 4);
            auto matrix =
                MatrixMultiply(MatrixScale(scale, scale, scale), MatrixRotateY(values.raw_get<float>(i + 3)));
            matrix.m12 = values.raw_get<float>(i);
            matrix.m13 = values.raw_get<float>(i + 1);
            matrix.m14 = values.raw_get<float>(i + 2);
            transforms.push_back(matrix);
        }
        setSurface(12);
        asset.draw(lit, level, transforms);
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
    void bindShadow() {
        SetShaderValueMatrix(lit.shader, lightMatrix, lightSpace);
        constexpr int slot = 10;
        rlEnableShader(lit.shader.id);
        rlActiveTextureSlot(slot);
        rlEnableTexture(depth.depth.id);
        rlSetUniform(shadowMap, &slot, SHADER_UNIFORM_INT, 1);
        rlActiveTextureSlot(0);
    }

    void drawGeometry(const rpc::Geometry& geometry, const Matrix& model) {
        if (!geometry.mesh().vboId) return;
        setSurface(0);
        DrawMesh(geometry.mesh(), shadowPass ? plain : lit, model);
    }

    void setPass(int value) { SetShaderValue(lit.shader, pass, &value, SHADER_UNIFORM_INT); }

    void setSurface(int value) {
        if (value == currentSurface) return;
        SetShaderValue(lit.shader, surface, &value, SHADER_UNIFORM_INT);
        currentSurface = value;
    }

    RenderTexture depth;
    rpc::PostProcess post;
    rpc::Reflection reflection;
    Material plain, lit;
    int lightMatrix, shadowMap, eye, sun, skySun, weather, fogDistance, time;
    int lampSlots, lampColors, lampCount, count = 0;
    int contacts, contactCount, segments = 0;
    int joints, blend, surface, pass, detail, currentSurface = 0;
    Matrix transform{};
    std::array<Vector4, 8> lamps{};
    std::array<Vector3, 8> colors{};
    std::array<Vector3, 64> points{};
    Camera3D view{};
    Vector3 direction{};
    Matrix lightSpace{};
    bool shadowPass = false;
};
} // namespace

void rpc::bindRenderer(sol::state& lua) {
    lua.new_usertype<StaticModel>("StaticModel", sol::constructors<StaticModel(const std::string&)>(),
                                  "release", &StaticModel::release);
    auto renderer = lua.new_usertype<Renderer>(
        "Renderer", sol::constructors<Renderer(int, const std::string&, const std::string&)>());
    renderer.set_function("beginShadow", &Renderer::beginShadow);
    renderer.set_function("endShadow", &Renderer::endShadow);
    renderer.set_function("effects", &Renderer::effects);
    renderer.set_function("sight", &Renderer::sight);
    renderer.set_function("beginEffects", &Renderer::beginEffects);
    renderer.set_function("endEffects", &Renderer::endEffects);
    renderer.set_function("begin", &Renderer::begin);
    renderer.set_function("studio", &Renderer::studio);
    renderer.set_function("pose", &Renderer::pose);
    renderer.set_function("part", &Renderer::part);
    renderer.set_function("light", &Renderer::light);
    renderer.set_function("contact", &Renderer::contact);
    renderer.set_function("atmosphere", &Renderer::atmosphere);
    renderer.set_function("beginReflection", &Renderer::beginReflection);
    renderer.set_function("endReflection", &Renderer::endReflection);
    renderer.set_function("particles", &Renderer::particles);
    renderer.set_function("draw", &Renderer::draw);
    renderer.set_function("attach", &Renderer::attach);
    renderer.set_function("objects", &Renderer::objects);
    renderer.set_function("finish", [](Renderer&) { EndMode3D(); });
    renderer.set_function("project", &Renderer::project);
}
