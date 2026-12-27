#pragma once

#include <raylib.h>
#include <rlgl.h>

#include <algorithm>

namespace rpc {
class Reflection {
  public:
    Reflection() = default;
    Reflection(const Reflection&) = delete;
    Reflection& operator=(const Reflection&) = delete;
    ~Reflection() {
        if (buffer.id) UnloadRenderTexture(buffer);
    }

    void setup(Shader shader) {
        sampler = GetShaderLocation(shader, "reflectionMap");
        plane = GetShaderLocation(shader, "reflectionPlane");
    }

    bool begin(float height) {
        const int width = std::min(GetScreenWidth(), 640);
        const int rows = std::max(1, width * GetScreenHeight() / std::max(1, GetScreenWidth()));
        if (width <= 0) return false;
        if (width != buffer.texture.width || rows != buffer.texture.height) {
            if (buffer.id) UnloadRenderTexture(buffer);
            buffer = LoadRenderTexture(width, rows);
            if (!IsRenderTextureValid(buffer)) {
                if (buffer.id) UnloadRenderTexture(buffer);
                buffer = {};
                return false;
            }
            SetTextureFilter(buffer.texture, TEXTURE_FILTER_BILINEAR);
            SetTextureWrap(buffer.texture, TEXTURE_WRAP_CLAMP);
        }
        elevation = height;
        drawing = true;
        BeginTextureMode(buffer);
        return true;
    }

    void finish() {
        EndMode3D();
        EndTextureMode();
        drawing = false;
        ready = true;
    }

    // Sample only the completed offscreen pass, never its active colour attachment.
    void bind(Shader shader) {
        const Vector2 state{elevation, drawing ? -1.0f : ready ? 1.0f : 0.0f};
        SetShaderValue(shader, plane, &state, SHADER_UNIFORM_VEC2);
        constexpr int slot = 9;
        rlEnableShader(shader.id);
        rlActiveTextureSlot(slot);
        rlEnableTexture(ready ? buffer.texture.id : rlGetTextureIdDefault());
        rlSetUniform(sampler, &slot, SHADER_UNIFORM_INT, 1);
        rlActiveTextureSlot(0);
        ready = false;
    }

  private:
    RenderTexture buffer{};
    int plane = -1, sampler = -1;
    float elevation = 0;
    bool drawing = false, ready = false;
};
} // namespace rpc
