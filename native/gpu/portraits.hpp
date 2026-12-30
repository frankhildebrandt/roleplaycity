#pragma once

#include "gpu/pipelines.hpp"
#include "graphics/frame.hpp"

#include <span>

namespace rpc {
class Geometry;
}

namespace rpc::gpu {
class Recorder;

// Pictures of whole trees from every side for the distant landscape. Each layer shows one tree of unit height from
// eight directions and three elevations. The layout must match shaders/cards.glsl.
class Portraits {
  public:
    static Target format(SDL_GPUTextureFormat depth) {
        return {lightFormat, depth, SDL_GPU_SAMPLECOUNT_1, false, true, true};
    }

    // Draw one layer for each tree with the shaders of the scene. The recorder must hold the inputs of a scene.
    void bake(Recorder& recorder, std::span<const Geometry* const> trees, SDL_GPUTextureFormat depth, Frame frame);
    SDL_GPUTexture* texture() const { return pictures.get(); }

  private:
    static constexpr int around = 8, elevations = 3;
    static constexpr Uint32 width = 48, height = 96, levels = 5;
    TextureHandle pictures;
};
} // namespace rpc::gpu
