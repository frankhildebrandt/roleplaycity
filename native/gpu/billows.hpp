#pragma once

#include "gpu/screen_pass.hpp"
#include "graphics/frame.hpp"

#include <array>

namespace rpc::gpu {
// Clouds with height, drawn into a picture of the whole sky. Each frame adds a strip, so the picture is always a
// little old. Two finished ones blend into each other meanwhile.
class Billows {
  public:
    // Throws std::runtime_error if the GPU refuses a resource.
    void show(bool wanted);
    // Draw the next strip, or the whole sky after a leap in time, weather or place.
    void advance(const Frame& frame, const SDL_GPUTextureSamplerBinding& noise);
    // Tell the shaders how old the two pictures are. Without them the sky keeps its flat layer.
    void publish(Frame& frame) const;
    std::array<SDL_GPUTexture*, 2> pictures() const { return {sky(0).texture.get(), sky(1).texture.get()}; }

  private:
    static constexpr Uint32 size = 1536, strips = 32;
    struct Sky {
        TextureHandle texture;
        Frame frame{};
    };

    // The older finished picture, the newer one, and the one in work.
    Sky& sky(int age) { return ring[(first + age) % ring.size()]; }
    const Sky& sky(int age) const { return ring[(first + age) % ring.size()]; }
    bool leaps(const Frame& frame) const;
    void drawStrip(const SDL_GPUTextureSamplerBinding& noise);
    void turn(const Frame& next);

    ScreenPass march;
    TextureHandle strip;
    std::array<Sky, 3> ring;
    Frame last{};
    size_t first{};
    Uint32 drawn{};
    int finished{}; // pictures that show the current sky, at most two
};
} // namespace rpc::gpu
