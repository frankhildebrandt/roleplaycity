#pragma once

#include <raylib.h>
#include <raymath.h>
#include <rlgl.h>
#include <external/glad.h>

namespace rpc {
class PostTarget {
  public:
    PostTarget() = default;
    PostTarget(const PostTarget&) = delete;
    PostTarget& operator=(const PostTarget&) = delete;
    ~PostTarget() { release(); }

    void release() {
        if (buffer.id) UnloadRenderTexture(buffer);
        buffer = {};
    }

    bool matches(int width, int height) const {
        return buffer.texture.width == width && buffer.texture.height == height;
    }

    // Keep the window's multisampling. Without MSAA we can draw straight into the two textures.
    bool begin(int width, int height) {
        if (!matches(width, height)) resize(width, height);
        if (!buffer.id) return false;
        if (offscreen) {
            const auto scale = rlGetMatrixModelview();
            BeginTextureMode(buffer);
            rlSetMatrixModelview(scale);
        }
        return true;
    }

    // A driver may reject a depth resolve between unlike window and texture formats.
    // The original frame is still on screen. Switch to rendering into the texture next frame.
    bool finish() {
        if (offscreen) {
            EndTextureMode();
            return true;
        }
        const auto w = buffer.texture.width, h = buffer.texture.height;
        rlCheckErrors();
        rlBindFramebuffer(RL_DRAW_FRAMEBUFFER, buffer.id);
        rlBlitFramebuffer(0, 0, w, h, 0, 0, w, h, GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);
        rlDisableFramebuffer();
        if (glGetError() == GL_NO_ERROR) return true;
        TraceLog(LOG_WARNING, "Postprocess: could not resolve screen buffers, switching to FXAA");
        offscreen = true;
        return false;
    }

    bool needsAA() const { return offscreen; }

    // Cover the physical framebuffer exactly, including fractional desktop scale factors.
    void draw(Shader shader, int depthMap) const {
        const auto scale = rlGetMatrixModelview();
        rlSetMatrixModelview(MatrixIdentity());
        BeginShaderMode(shader);
        SetShaderValueTexture(shader, depthMap, buffer.depth);
        const float width = static_cast<float>(buffer.texture.width);
        const float height = static_cast<float>(buffer.texture.height);
        DrawTextureRec(buffer.texture, {0, 0, width, -height}, {}, WHITE);
        EndShaderMode();
        rlSetMatrixModelview(scale);
    }

  private:
    void resize(int width, int height) {
        release();
        if (!offscreen) {
            int samples = 0;
            glGetIntegerv(GL_SAMPLES, &samples);
            offscreen = samples < 2;
        }
        buffer.id = rlLoadFramebuffer();
        buffer.texture = {0, width, height, 1, PIXELFORMAT_UNCOMPRESSED_R8G8B8A8};
        if (!buffer.id) return;
        buffer.texture.id = rlLoadTexture(nullptr, width, height, buffer.texture.format, 1);
        buffer.depth = {rlLoadTextureDepth(width, height, false), width, height, 1, 0};
        rlFramebufferAttach(buffer.id, buffer.texture.id, RL_ATTACHMENT_COLOR_CHANNEL0,
                            RL_ATTACHMENT_TEXTURE2D, 0);
        rlFramebufferAttach(buffer.id, buffer.depth.id, RL_ATTACHMENT_DEPTH, RL_ATTACHMENT_TEXTURE2D, 0);
        if (!buffer.texture.id || !buffer.depth.id || !rlFramebufferComplete(buffer.id)) {
            TraceLog(LOG_WARNING, "Postprocess: framebuffer unavailable, rendering directly");
            UnloadRenderTexture(buffer);
            buffer.id = 0;
            return;
        }
        SetTextureFilter(buffer.texture, TEXTURE_FILTER_BILINEAR);
        SetTextureWrap(buffer.texture, TEXTURE_WRAP_CLAMP);
    }

    RenderTexture buffer{};
    bool offscreen = false;
};
} // namespace rpc
