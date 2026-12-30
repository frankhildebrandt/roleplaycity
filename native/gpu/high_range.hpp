#pragma once

#include "gpu/screen_pass.hpp"

#include <SDL3/SDL_video.h>

namespace rpc::gpu {
// Shows lamps, the sun and glints brighter than the white of menus on a display that can do so. The canvas stays an
// ordinary picture. Its alpha tells how far the light of a pixel goes beyond white, and whatever covers it with full
// alpha takes that away again.
class HighRange {
  public:
    // The player's choice. Without a fitting display it changes nothing.
    void want(bool enabled) { wanted = enabled; }
    // Ask the display below the window again, because the window may have moved. Call it between frames.
    void measure(SDL_Window* window);
    // Test the picture without such a display.
    void pretend(float brightest) { headroom = supported = brightest > 1 ? brightest : 1; }
    // The driver refused the output, so leave this display alone.
    void refuse() { supported = 1; }
    // The brightest light on the display as a multiple of white. 1 means none beyond it.
    float brightest() const { return supported; }
    bool active() const { return wanted && supported > 1; }

    // A canvas without marks holds an ordinary picture, whatever its alpha says.
    void mark(bool enabled) { marked = enabled; }
    // Throws std::runtime_error if the shader is not available.
    void prepare();
    // Write linear light into a floating-point texture.
    bool draw(SDL_GPUTexture* output, SDL_GPUTexture* canvas) const;
    // Release the pass before its device.
    void release();

  private:
    struct alignas(16) Draw {
        float white, reach;
    };

    ScreenPass pass;
    SamplerHandle nearest;
    float headroom = 1, supported = 1, white = 1;
    bool wanted{}, marked{};
};
} // namespace rpc::gpu
