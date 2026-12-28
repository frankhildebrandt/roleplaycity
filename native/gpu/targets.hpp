#pragma once

#include "gpu/pipelines.hpp"
#include <raylib.h>

namespace rpc::gpu {
// The main scene is sampled by the lens. Water samples a second, smaller view.
class Targets {
  public:
    Targets();
    bool reflect(float elevation);
    Vector2 reflectionPlane();
    SDL_GPUTexture* reflection() const { return drawing || !valid ? nullptr : mirror.color.get(); }
    SDL_GPUTexture* depth() const { return screen.depth.get(); }
    SDL_GPURenderPass* begin(Vector3 eye, Matrix clip, SDL_GPUTexture* target, bool preserve);
    const Target& format() const { return formats; }
    void finish();

  private:
    struct Pair {
        TextureHandle color, depth;
        Uint32 w{}, h{};
    };
    void resize(Pair& pair, Uint32 width, Uint32 height, bool withColor);
    Pair screen, mirror;
    Target formats;
    float height{};
    bool drawing{}, valid{}, ready{};
    PassHandle pass;
};
} // namespace rpc::gpu
