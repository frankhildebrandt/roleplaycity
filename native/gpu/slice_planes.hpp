#pragma once

#include "gpu/handle.hpp"
#include "graphics/skylight.hpp"

#include <array>

namespace rpc::gpu {
// Several slices of a volume, drawn side by side in one pass and then copied into it. They are independent 2D targets,
// because a 3D mip shares a single Vulkan layout across all its planes.
class SlicePlanes {
  public:
    static constexpr int count = SkylightGrid::slicesPerFrame;

    SlicePlanes(SDL_GPUTextureFormat format, Uint32 side);
    SDL_GPURenderPass* begin(SDL_GPUCommandBuffer* command, SDL_FColor empty) const;
    // Only a restart at plane zero may discard all previously calculated heights.
    void store(SDL_GPUCommandBuffer* command, SDL_GPUTexture* volume, int first) const;

  private:
    Uint32 side;
    std::array<TextureHandle, count> planes;
};

// A pipeline whose lights, a strip of four corners each, add up in all planes of a pass.
PipelineHandle addingPipeline(const char* vertex, const char* fragment, SDL_GPUTextureFormat format);

// A texture with one or more slices, each of them a square.
TextureHandle squareTexture(SDL_GPUTextureFormat format, SDL_GPUTextureUsageFlags usage, Uint32 side,
                            Uint32 slices = 1);
} // namespace rpc::gpu
