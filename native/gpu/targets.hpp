#pragma once

#include "gpu/pipelines.hpp"
#include <raylib.h>

namespace rpc::gpu {
// The main scene is sampled by the lens. Water samples a second, smaller view.
class Targets {
  public:
    Targets();
    // Record the scene as light or as display values. The mirror image follows with its next frame.
    void collectLight(bool enabled) { formats.color = enabled ? lightFormat : displayFormat; }
    bool reflect(float elevation, Uint32 maxWidth);
    Vector2 reflectionPlane();
    SDL_GPUTexture* reflection() const { return drawing || !valid ? nullptr : mirror.color.get(); }
    SDL_GPUTexture* depth() const { return screen.depth.get(); }
    // The next begin() writes this format. The mirror image follows its own setting.
    Target format(bool collectsLight) const;
    SDL_GPURenderPass* begin(Vector3 eye, Matrix clip, SDL_GPUTexture* target, bool preserve,
                             SDL_GPUTextureFormat colorFormat);
    const Target& sceneFormat() const { return formats; }
    void finish();

  private:
    struct Pair {
        TextureHandle color, depth;
        Uint32 w{}, h{};
        SDL_GPUTextureFormat format{};
    };
    void resize(Pair& pair, Uint32 width, Uint32 height, bool withColor);
    Pair screen, mirror;
    Target formats;
    float height{};
    bool drawing{}, valid{}, ready{};
    PassHandle pass;
};
} // namespace rpc::gpu
