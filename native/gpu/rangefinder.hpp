#pragma once

#include <raylib.h>

#include "gpu/screen_pass.hpp"

#include <optional>
#include <utility>

namespace rpc::gpu {
// Tells how far away something in the picture is. Reading it back waits for the graphics card, so ask only on a click.
class Rangefinder {
  public:
    // A place in the next picture, as shares from its upper left corner.
    void aim(Vector2 at) { place = at; }
    // Measure what was asked for. The scale turns stored depth into metres, see ViewRays.
    void measure(SDL_GPUTexture* depth, Vector2 scale);
    // The distance in metres, once.
    std::optional<float> take() { return std::exchange(metres, {}); }

  private:
    ScreenPass pass;
    SamplerHandle nearest;
    TextureHandle dot;
    std::optional<Vector2> place;
    std::optional<float> metres;
};
} // namespace rpc::gpu
