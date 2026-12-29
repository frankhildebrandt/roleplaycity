#pragma once

#include "post_camera.hpp"
#include "post_target.hpp"
#include "trance.hpp"

#include <algorithm>
#include <optional>
#include <string>
#include <utility>

namespace rpc {
class PostProcess {
  public:
    PostProcess() = default;
    PostProcess(const PostProcess&) = delete;
    PostProcess& operator=(const PostProcess&) = delete;
    ~PostProcess() {
        if (shader.id) UnloadShader(shader);
    }

    // An unsupported post shader must leave the regular world renderer usable.
    bool setup(const std::string& fragment) {
        if (shader.id) UnloadShader(shader);
        target.release();
        previous.reset();
        shader = LoadShaderFromMemory(nullptr, fragment.c_str());
        if (IsShaderValid(shader) && shader.id != rlGetShaderIdDefault()) {
            depthMap = GetShaderLocation(shader, "depthMap");
            projection = GetShaderLocation(shader, "cameraProjection");
            reprojection = GetShaderLocation(shader, "previousClip");
            lens = GetShaderLocation(shader, "lens");
            light = GetShaderLocation(shader, "lightDirection");
            rays = GetShaderLocation(shader, "rayCount");
            antialias = GetShaderLocation(shader, "antialias");
            entranced = GetShaderLocation(shader, "entranced");
            drift = GetShaderLocation(shader, "drift");
            veil = GetShaderLocation(shader, "veil");
            tone = GetShaderLocation(shader, "tone");
            if (std::min({depthMap, projection, reprojection, lens, light, rays, antialias,
                          entranced, drift, veil, tone, shader.locs[SHADER_LOC_MAP_DIFFUSE]}) >= 0)
                return true;
        }
        TraceLog(LOG_WARNING, "Postprocess: incompatible shader, rendering directly");
        UnloadShader(shader);
        shader = {};
        return false;
    }

    void trance(const Trance& seen) { altered = seen; }

    bool begin(float motion, float blur, float focus, int quality, float seconds) {
        settings = {std::clamp(motion, 0.0f, 1.0f), std::clamp(blur, 0.0f, 1.0f), focus};
        rayCount = std::clamp(quality, 0, 3);
        dt = seconds;
        shown = std::exchange(altered, {});
        if (!shader.id || (settings.x == 0 && settings.y == 0 && !rayCount && !shown)) {
            previous.reset();
            target.release();
            return false;
        }
        const auto width = GetRenderWidth(), height = GetRenderHeight();
        if (!target.matches(width, height)) previous.reset();
        active = width > 0 && height > 0 && target.begin(width, height);
        return active;
    }

    // Only the main colour pass is enclosed in begin/finish. Reflections have their own camera.
    void camera(Vector3 eye, Vector3 sun) {
        if (!active) return;
        const PostCamera current(eye);
        const bool trackMotion = settings.x > 0;
        if (trackMotion && previous && current.hasMotion(*previous, dt)) {
            settings.x *= std::min(1.5f, 1.0f / (90.0f * dt));
            SetShaderValueMatrix(shader, reprojection, current.toPreviousClip(*previous));
        } else {
            settings.x = 0;
        }
        if (trackMotion)
            previous = current;
        else
            previous.reset();
        const auto direction = Vector3Transform(sun, current.rotation);
        SetShaderValueMatrix(shader, projection, current.projection);
        SetShaderValue(shader, light, &direction, SHADER_UNIFORM_VEC3);
    }

    bool defocus() const { return active && settings.y > 0; }
    void resetHistory() { previous.reset(); }

    void finish() {
        if (!active) return;
        active = false;
        const int aa = target.needsAA();
        if (!aa && settings.x == 0 && settings.y == 0 && !rayCount && !shown) return;
        if (!target.finish()) return;
        SetShaderValue(shader, lens, &settings, SHADER_UNIFORM_VEC3);
        SetShaderValue(shader, rays, &rayCount, SHADER_UNIFORM_INT);
        SetShaderValue(shader, antialias, &aa, SHADER_UNIFORM_INT);
        const int seen = shown.has_value();
        const auto view = shown.value_or(Trance{});
        SetShaderValue(shader, entranced, &seen, SHADER_UNIFORM_INT);
        SetShaderValue(shader, drift, &view.drift, SHADER_UNIFORM_VEC4);
        SetShaderValue(shader, veil, &view.veil, SHADER_UNIFORM_VEC4);
        SetShaderValue(shader, tone, &view.tone, SHADER_UNIFORM_VEC4);
        target.draw(shader, depthMap);
    }

  private:
    PostTarget target;
    Shader shader{};
    int depthMap, projection, reprojection, lens, light, rays, antialias, entranced, drift, veil, tone;
    std::optional<Trance> altered, shown;
    std::optional<PostCamera> previous;
    Vector3 settings{};
    int rayCount = 0;
    float dt = 0;
    bool active = false;
};
} // namespace rpc
