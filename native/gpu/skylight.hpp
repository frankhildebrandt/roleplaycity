#pragma once

#include "graphics/skylight.hpp"
#include "gpu/handle.hpp"
#include "gpu/slice_planes.hpp"

#include <array>
#include <functional>

namespace rpc::gpu {
// A top-down height map feeds one volume while the world reads the last completed one.
class Skylight {
  public:
    Skylight();
    Skylight(const Skylight&) = delete;
    Skylight& operator=(const Skylight&) = delete;

    // Draw the cover relative to origin() using the returned GL clip matrix.
    Matrix begin(Vector3 focus);
    void finish();
    Vector3 origin() const { return grid.origin(); }
    // Bake the next slices. Another volume with the same grid can follow with the same target and slice.
    void advance(const std::function<void(int target, int slice)>& also = {});
    void publish(Frame& frame) const { grid.publish(frame); }

    SDL_GPURenderPass* pass() const { return active.get(); }
    // Height above origin() and what covers each place. See shaders/cover.fs.
    SDL_GPUTexture* fromAbove() const { return cover.get(); }
    SDL_GPUTexture* texture() const { return volumes[current()].get(); }
    int remaining() const { return grid.remaining(); }
    int current() const { return grid.current(); }
    SDL_GPUTextureFormat depthFormat() const { return SDL_GPU_TEXTUREFORMAT_D16_UNORM; }

  private:
    SkylightGrid grid;
    PipelineHandle pipeline;
    SamplerHandle sampler;
    TextureHandle cover, depth;
    std::array<TextureHandle, 2> volumes;
    SlicePlanes planes;
    PassHandle active;
};
} // namespace rpc::gpu
