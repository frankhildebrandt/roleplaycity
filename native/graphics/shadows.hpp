#pragma once

#include "frame.hpp"
#ifndef RPC_GPU
#include "program.hpp"
#endif

#include <array>
#include <cmath>
#include <stdexcept>
#include <utility>

namespace rpc {
// Camera-relative light views shared by the GL and SDL depth passes.
class ShadowCascades {
  public:
    explicit ShadowCascades(int resolution) : size(resolution) {}

    bool needsResize(int resolution) const {
        if (resolution < 1 || resolution > 4096) throw std::invalid_argument("Invalid shadow resolution");
        return size != resolution;
    }

    // Keep the projection in GL clip space. The SDL vertex shader converts depth for the rasterizer.
    Matrix project(int index, Vector3 focus, Vector3 direction, float span, float nearClip, float farClip) {
        const double half = span * 0.5;
        const auto projection = MatrixOrtho(-half, half, -half, half, nearClip, farClip);
        auto& layer = layers[index];
        layer.focus = focus;
        layer.clip = MatrixMultiply(MatrixLookAt(direction * 80, {}, {0, 1, 0}), projection);
        layer.scale = {span / size, 1.0f / size, farClip - nearClip, 1};
        return projection;
    }

    // Follow a moving focus in whole texels, so the edges of standing objects do not crawl.
    Vector3 snap(Vector3 focus, Vector3 direction, float span) const {
        const float texel = span / size, block = 16;
        const Vector3 anchor{std::round(focus.x / block) * block, 0, std::round(focus.z / block) * block};
        auto rotation = MatrixLookAt(direction, {}, {0, 1, 0});
        rotation.m14 = 0;
        auto offset = Vector3Transform(focus - anchor, rotation);
        offset.x = std::round(offset.x / texel) * texel;
        offset.y = std::round(offset.y / texel) * texel;
        return anchor + Vector3Transform(offset, MatrixTranspose(rotation));
    }

    const Matrix& clip(int index) const { return layers[index].clip; }
    Vector3 origin(int index) const { return layers[index].focus; }

    // Publish all layers relative to the camera so distant world coordinates keep their precision.
    void publish(Frame& frame) const {
        const auto toTexture = MatrixMultiply(MatrixScale(0.5f, 0.5f, 0.5f), MatrixTranslate(0.5f, 0.5f, 0.5f));
        for (int i = 0; i < cascadeCount; ++i) {
            const auto& layer = layers[i];
            const auto shift = frame.origin - layer.focus;
            const auto model = MatrixTranslate(shift.x, shift.y, shift.z);
            frame.shadowMatrix[i] = MatrixToFloatV(MatrixMultiply(MatrixMultiply(model, layer.clip), toTexture));
            frame.cascade[i] = layer.scale;
        }
    }

  private:
    struct Layer {
        Matrix clip{};
        Vector3 focus{};
        Vector4 scale{};
    };

    int size;
    std::array<Layer, cascadeCount> layers{};
};

#ifndef RPC_GPU
// Depth layers seen from the light. The scene redraws the near one every frame and keeps the others.
class Shadows {
  public:
    explicit Shadows(int size) : cascades(size) {
        glGenTextures(1, &texture);
        bindTexture(shadowDepthUnit, GL_TEXTURE_2D_ARRAY, texture);
        glActiveTexture(GL_TEXTURE0 + shadowDepthUnit);
        glTexImage3D(GL_TEXTURE_2D_ARRAY, 0, GL_DEPTH_COMPONENT24, size, size, cascadeCount, 0,
                     GL_DEPTH_COMPONENT, GL_UNSIGNED_INT, nullptr);
        const auto parameter = [](GLenum name, GLint value) {
            glTexParameteri(GL_TEXTURE_2D_ARRAY, name, value);
        };
        parameter(GL_TEXTURE_MAX_LEVEL, 0);
        parameter(GL_TEXTURE_MIN_FILTER, GL_NEAREST);
        parameter(GL_TEXTURE_MAG_FILTER, GL_NEAREST);
        parameter(GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
        parameter(GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
        glActiveTexture(GL_TEXTURE0);
        // The second unit reads the same texture through a filtered depth comparison.
        glGenSamplers(1, &comparison);
        glSamplerParameteri(comparison, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
        glSamplerParameteri(comparison, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
        glSamplerParameteri(comparison, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
        glSamplerParameteri(comparison, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
        glSamplerParameteri(comparison, GL_TEXTURE_COMPARE_MODE, GL_COMPARE_REF_TO_TEXTURE);
        glSamplerParameteri(comparison, GL_TEXTURE_COMPARE_FUNC, GL_LEQUAL);
        glBindSampler(shadowUnit, comparison);
        bindTexture(shadowUnit, GL_TEXTURE_2D_ARRAY, texture);
        for (int i = 0; i < cascadeCount; ++i)
            attach(targets[i], i, size);
    }
    Shadows(const Shadows&) = delete;
    Shadows& operator=(const Shadows&) = delete;
    ~Shadows() {
        for (auto& target : targets)
            glDeleteFramebuffers(1, &target.id);
        glDeleteSamplers(1, &comparison);
        glDeleteTextures(1, &texture);
    }

    // The new array is bound by the constructor before the old framebuffers retire.
    void resize(int size) {
        if (!cascades.needsResize(size)) return;
        Shadows next(size);
        std::swap(cascades, next.cascades);
        std::swap(texture, next.texture);
        std::swap(comparison, next.comparison);
        std::swap(targets, next.targets);
    }

    // Look from 80 m toward the focus. raylib keeps the matrices for skinned meshes, see origin() for ours.
    void begin(int index, Vector3 focus, Vector3 direction, float span, float nearClip, float farClip) {
        BeginTextureMode(targets[index]);
        ClearBackground(WHITE);
        BeginMode3D({focus + direction * 80, focus, {0, 1, 0}, span, CAMERA_ORTHOGRAPHIC});
        rlSetMatrixProjection(cascades.project(index, focus, direction, span, nearClip, farClip));
    }

    void follow(int index, Vector3 focus, Vector3 direction, float span, float range) {
        begin(index, cascades.snap(focus, direction, span), direction, span, 80 - range, 80 + range);
        glEnable(GL_DEPTH_CLAMP);
    }

    static void finish() {
        glDisable(GL_DEPTH_CLAMP);
        EndMode3D();
        EndTextureMode();
    }

    const Matrix& clip(int index) const { return cascades.clip(index); }
    Vector3 origin(int index) const { return cascades.origin(index); }
    void publish(Frame& frame) const { cascades.publish(frame); }

  private:
    void attach(RenderTexture& target, int index, int size) const {
        target.texture.width = target.texture.height = size;
        target.id = rlLoadFramebuffer();
        rlEnableFramebuffer(target.id);
        glFramebufferTextureLayer(GL_FRAMEBUFFER, GL_DEPTH_ATTACHMENT, texture, 0, index);
        glDrawBuffer(GL_NONE);
        glReadBuffer(GL_NONE);
        const bool ready = glCheckFramebufferStatus(GL_FRAMEBUFFER) == GL_FRAMEBUFFER_COMPLETE;
        glClear(GL_DEPTH_BUFFER_BIT);
        rlDisableFramebuffer();
        if (!ready) throw std::runtime_error("Shadow framebuffer not available");
    }

    ShadowCascades cascades;
    unsigned int texture = 0, comparison = 0;
    std::array<RenderTexture, cascadeCount> targets{};
};
#endif
} // namespace rpc
