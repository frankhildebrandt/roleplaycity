#pragma once

#include "gpu/display.hpp"
#include "gpu/screen_pass.hpp"
#include "graphics/frame.hpp"
#include "graphics/view_rays.hpp"

#include <span>

namespace rpc::gpu {
// What the sun meets on its way through the air in front of the camera.
struct Morning {
    const Frame& frame;
    ViewRays rays;
    std::span<const SDL_GPUTextureSamplerBinding> daylight; // see Samplers::daylight()
    SDL_GPUTexture* depth;
};

// Draws the rays of sun and moon between the shadows of trees, houses and clouds into the light of the scene.
class Sunrays {
  public:
    Sunrays();
    // Without the effect there is no texture.
    void show(bool wanted);
    void draw(SDL_GPUTexture* light, Extent size, const Morning& morning);

  private:
    bool resize(Extent wanted);

    ScreenPass march, smooth, blend;
    SamplerHandle nearest;
    TextureHandle raw, air;
    Extent half{};
    bool shown{};
};
} // namespace rpc::gpu
