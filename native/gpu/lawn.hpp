#pragma once

#include "gpu/handle.hpp"
#include "graphics/lawn.hpp"

namespace rpc::gpu {
// The ground as a texture on which shaders/grass.vs plants its blades.
class Lawn {
  public:
    static constexpr Uint32 vertices = 5, instances = 3 * 150 * 150; // three rings, see shaders/lawn.glsl

    void show(bool wanted) { shown = wanted; }
    void fill(float x, float z, std::span<const LawnTiles::Sample> samples);
    explicit operator bool() const { return shown && map; }
    SDL_GPUTexture* texture() const { return map.get(); }
    const auto& tiles() const { return ground.tiles(); }

  private:
    LawnTiles ground;
    TextureHandle map;
    bool shown = false;
};
} // namespace rpc::gpu
