#pragma once

#include "gpu/display.hpp"
#include "gpu/screen_pass.hpp"
#include "graphics/proof.hpp"

#include <array>

namespace rpc::gpu {
// Collects the light of one or many frames and develops it like a photograph. An 8K picture needs four rasters at a
// time. Nothing here exists while nobody takes a picture.
class Darkroom {
  public:
    struct Sight {
        SDL_GPUTexture* depth;
        Vector2 scale;  // turns stored depth into metres, see ViewRays
        float focus, aperture;
        Uint32 glowing; // the display can show light beyond white
    };

    // Return where the lens has to write the frame. Throws std::runtime_error if the driver refuses a texture.
    SDL_GPUTexture* open(Extent wanted);
    bool develop(SDL_GPUTexture* output, const Plate& plate, const Proof& proof, const Sight& sight);
    void close() { *this = {}; }

  private:
    void prepare();

    ScreenPass start, add, print;
    SamplerHandle nearest;
    TextureHandle frame;
    std::array<TextureHandle, 4> plates;
    Extent size{};
};
} // namespace rpc::gpu
