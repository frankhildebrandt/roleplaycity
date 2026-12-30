#pragma once

#include "gpu/screen_pass.hpp"

namespace rpc::gpu {
// Finds the shape of every edge in a picture of display values and blends only the pixels along it.
class Smaa {
  public:
    Smaa() = default;
    // Build the private pipelines alongside the other post-processing passes.
    void compile();
    // Upload through the shared mesh transfer buffer on the main thread.
    void uploadTables();
    // The format of the smooth picture. Throws std::runtime_error if the driver refuses it.
    void print(SDL_GPUTextureFormat format);
    // A size of zero releases the textures.
    void resize(Uint32 width, Uint32 height);
    // Return the smooth picture, or the given one when a pass fails.
    SDL_GPUTexture* draw(SDL_GPUTexture* picture) const;

  private:
    ScreenPass find, weigh, blend;
    SamplerHandle linear;
    TextureHandle area, search, edges, weights, smooth;
    SDL_GPUTextureFormat tones{};
    Uint32 w{}, h{};
};
} // namespace rpc::gpu
