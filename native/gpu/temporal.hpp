#pragma once

#include "gpu/screen_pass.hpp"

#include <raylib.h>

#include <array>

namespace rpc::gpu {
// Collects many frames in one picture. Every frame is shifted by a part of a pixel, so together they show edges and
// details that a single one misses.
class Temporal {
  public:
    // What the scene recorded in the same frame.
    struct Frame {
        SDL_GPUTexture *picture, *motion, *depth;
    };

    Temporal() = default;
    // Throws std::runtime_error if a shader or texture is not available.
    void setup();
    // The size of the collected picture. Zero releases the textures.
    void resize(Uint32 width, Uint32 height);
    // Choose the shift of the next frame in clip space, for a scene of this size.
    Vector2 advance(Uint32 width, Uint32 height);
    void reset() { fresh = true; }
    // Return the collected picture, or the given one when the pass fails.
    SDL_GPUTexture* draw(const Frame& frame);

  private:
    struct alignas(16) Draw {
        Vector2 shift;
        float patience;
        Uint32 fresh;
    };

    ScreenPass collect;
    SamplerHandle linear, nearest;
    std::array<TextureHandle, 2> pictures;
    Uint32 w{}, h{}, step{};
    Vector2 shift{};
    float patience{};
    bool fresh = true;
};
} // namespace rpc::gpu
