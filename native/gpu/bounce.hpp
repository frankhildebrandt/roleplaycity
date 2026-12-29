#pragma once

#include <raylib.h>

#include "gpu/screen_pass.hpp"
#include "gpu/targets.hpp"
#include "graphics/post_camera.hpp"

namespace rpc::gpu {
// Light that surfaces in the picture send to others nearby, at a quarter of the size of the scene.
class Bounce {
  public:
    Bounce() = default;
    // Throws std::runtime_error if a shader or texture is not available.
    void setup();
    // A size of zero releases the textures.
    void resize(Uint32 width, Uint32 height);
    // Return the arriving light and its distance, or nothing when the scene tells no distance or colour.
    SDL_GPUTexture* draw(const PostCamera& camera, SDL_GPUTexture* scene, const Surfaces& seen) const;

  private:
    ScreenPass measure, shrink, gather, smooth;
    SamplerHandle nearest, linear;
    TextureHandle shape, light, raw, arriving;
    Uint32 rows{};
};
} // namespace rpc::gpu
