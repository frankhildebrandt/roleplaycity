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
    void resize(Uint32 width, Uint32 height);
    // Light above the threshold spreads. Return the glow at a quarter of the size.
    SDL_GPUTexture* spread(SDL_GPUTexture* light, float threshold) const;

  private:
    static constexpr int levels = 5;
    void pass(const ScreenPass& program, SDL_GPUTexture* from, SDL_GPUTexture* to, float value) const;

    ScreenPass down, up;
    SamplerHandle linear;
    std::array<TextureHandle, levels> chain;
};
} // namespace rpc::gpu
