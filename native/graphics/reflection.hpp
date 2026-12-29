#pragma once

#include "program.hpp"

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

    bool begin(float height, int maxWidth) {
        const int width = std::min(GetScreenWidth(), maxWidth);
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
    void publish(Frame& frame) {
        frame.reflectionPlane = {elevation, drawing ? -1.0f : ready ? 1.0f : 0.0f};
        bindTexture(reflectionUnit, GL_TEXTURE_2D, ready ? buffer.texture.id : rlGetTextureIdDefault());
        ready = false;
    }

    // The mirror image must not show anything below the reflecting surface.
    bool active() const { return drawing; }

  private:
    RenderTexture buffer{};
    float elevation = 0;
    bool drawing = false, ready = false;
};
} // namespace rpc
