#pragma once

#include "gpu/screen_pass.hpp"

#include <array>

namespace rpc::gpu {
// Lets very bright light spill over its surroundings, as in an eye or a lens.
class Bloom {
  public:
    Bloom() = default;
    // Throws std::runtime_error if a shader or texture is not available.
    void setup();
    // A size of zero releases the textures.
    void resize(Uint32 width, Uint32 height, bool fine = false);
    // Light above the threshold spreads. Ultra adds a half-resolution level for small light sources.
    SDL_GPUTexture* spread(SDL_GPUTexture* light, float threshold) const;

  private:
    static constexpr int levels = 6;
    int first = 1;
    void pass(const ScreenPass& program, SDL_GPUTexture* from, SDL_GPUTexture* to, float value) const;

    ScreenPass down, up;
    SamplerHandle linear;
    std::array<TextureHandle, levels> chain;
};
} // namespace rpc::gpu
