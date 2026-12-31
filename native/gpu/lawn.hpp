#pragma once

#include "gpu/handle.hpp"
#include "graphics/lawn.hpp"
#include "graphics/lawn_patches.hpp"

namespace rpc::gpu {
// The ground as a texture on which shaders/grass.vs plants its blades.
class Lawn {
  public:
    static constexpr Uint32 vertices = 5; // of a blade

    void show(bool wanted) { shown = wanted; }
    void fill(float x, float z, std::span<const LawnTiles::Sample> samples);
    explicit operator bool() const { return shown && map; }
    SDL_GPUTexture* texture() const { return map.get(); }
    const auto& tiles() const { return ground.tiles(); }
    std::span<const LawnPatches::Batch> gather(const Frame& frame) { return patches.gather(ground, frame); }

  private:
    LawnTiles ground;
    LawnPatches patches;
    TextureHandle map;
    bool shown = false;
};
} // namespace rpc::gpu
