#pragma once

#include "gpu/handle.hpp"

namespace rpc::gpu {
// World samplers use trilinear repeat across the full mip chain, including the 1x1 mean of each layer.
class Materials {
  public:
    Materials();
    void bake(int side);

    SDL_GPUTexture* noise() const { return noiseMap.get(); }
    SDL_GPUTexture* colors() const { return colorMap.get(); }
    SDL_GPUTexture* relief() const { return reliefMap.get(); }

  private:
    TextureHandle noiseMap, colorMap, reliefMap;
    PipelineHandle pipeline;
    int size{};
};
} // namespace rpc::gpu
