#pragma once

#include "gpu/screen_pass.hpp"
#include "graphics/frame.hpp"

#include <array>

namespace rpc::gpu {
// Follows the brightness of the picture the way an eye does, with a short delay. Everything stays on the graphics
// card, so no frame waits for a measurement.
class Iris {
  public:
    Iris() = default;
    // Throws std::runtime_error if a shader or texture is not available.
    void setup();
    // Without use for it the textures are released.
    void prepare(bool wanted);
    // Start with the next picture as if the eye had seen it for a while.
    void forget() { known = false; }
    // Return a single pixel with the exposure in green, or nothing while it is switched off.
    SDL_GPUTexture* adapt(SDL_GPUTexture* light, const Frame& frame, float seconds);

  private:
    ScreenPass measure, settle;
    SamplerHandle linear, nearest;
    TextureHandle meter;
    std::array<TextureHandle, 2> memory; // the last frame and this one take turns
    size_t current = 0;
    bool known = false;
};
} // namespace rpc::gpu
