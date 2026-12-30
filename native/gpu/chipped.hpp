#pragma once

#include "gpu/display.hpp"
#include "gpu/screen_pass.hpp"
#include "gpu/targets.hpp"
#include "graphics/post_camera.hpp"

namespace rpc::gpu {
// Wears and chips the edges of stone in the finished light of the scene. It finds them by their depth, so models and
// painted geometry need nothing of their own.
class Chipped {
  public:
    // What the pass needs from the scene.
    struct Masonry {
        const PostCamera& camera;
        Surfaces surfaces;
        SDL_GPUTextureSamplerBinding noise;
    };

    Chipped();
    // Without the effect there is no texture.
    void show(bool wanted);
    void draw(SDL_GPUTexture* light, Extent size, const Masonry& masonry);

  private:
    bool copy(SDL_GPUTexture* light, Extent size);

    ScreenPass pass;
    SamplerHandle nearest;
    TextureHandle before;
    Extent held{};
    bool shown = false;
};
} // namespace rpc::gpu
