#pragma once

#include "graphics/shadows.hpp"
#include "gpu/handle.hpp"

namespace rpc::gpu {
// A pass replaces one cascade. The other layers stay available for subsequent frames.
class Shadows {
  public:
    explicit Shadows(int resolution);
    Shadows(const Shadows&) = delete;
    Shadows& operator=(const Shadows&) = delete;

    void resize(int resolution);
    void begin(int index, Vector3 focus, Vector3 direction, float span, float nearClip, float farClip);
    // The caller disables depth clipping in the pipeline for these sun cascades.
    void follow(int index, Vector3 focus, Vector3 direction, float span, float range);
    void finish();

    const Matrix& clip(int index) const { return cascades.clip(index); }
    Vector3 origin(int index) const { return cascades.origin(index); }
    void publish(Frame& frame) const { cascades.publish(frame); }

    SDL_GPURenderPass* pass() const { return active.get(); }
    SDL_GPUTexture* texture() const { return depth.get(); }
    SDL_GPUTextureFormat depthFormat() const { return format; }

  private:
    ShadowCascades cascades;
    SDL_GPUTextureFormat format;
    TextureHandle depth;
    PassHandle active;
};
} // namespace rpc::gpu
