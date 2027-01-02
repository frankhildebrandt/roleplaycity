#pragma once

#include <raylib.h>

#include "gpu/screen_pass.hpp"
#include "gpu/targets.hpp"

namespace rpc::gpu {
// Blurs what is out of focus into discs, as the aperture of a camera does. Foreground and background have a layer of
// their own in half resolution, so neither leaks over the edges of a sharp figure.
class Bokeh {
  public:
    struct Lens {
        Vector2 depth;       // turns stored depth into metres, see ViewRays
        float focus, strength;
        bool tracked;        // the mask of the camera owner shares its texture with the motion
        float aperture;      // radius of the disc at infinity as a share of the picture, zero for the lens of the game
    };

    Bokeh() = default;
    // Throws std::runtime_error if a shader or texture is not available.
    void setup();
    // The format of the picture. Throws std::runtime_error if the driver refuses it.
    void print(SDL_GPUTextureFormat format);
    // A size of zero releases the textures.
    void resize(Uint32 width, Uint32 height);
    // Return the picture with its blur, or the given one when nothing can tell the distances.
    SDL_GPUTexture* draw(SDL_GPUTexture* picture, const Surfaces& seen, const Lens& lens);

  private:
    // Half the picture, then a quarter and an eighth for discs that are too wide to search for there.
    static constexpr int steps = 3;
    struct Layers {
        TextureHandle sharp, tiles, raw, far, near;
    };
    void prepare(int step);
    Layers layers[steps];

    ScreenPass split, shrink, measure, spreadFar, fill, spreadNear, merge;
    SamplerHandle nearest, linear;
    TextureHandle result;
    SDL_GPUTextureFormat tones{};
    Uint32 w{}, h{};
};
} // namespace rpc::gpu
