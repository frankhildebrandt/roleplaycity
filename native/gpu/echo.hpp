#pragma once

#include "gpu/screen_pass.hpp"
#include "gpu/targets.hpp"
#include "graphics/post_camera.hpp"

#include <utility>

namespace rpc::gpu {
// Keeps the light and the distances of one frame, so smooth surfaces of the next one can mirror them.
class Echo {
  public:
    Echo() = default;
    // Throws std::runtime_error if a shader or texture is not available.
    void setup();
    // A size of zero releases the picture.
    void resize(Uint32 width, Uint32 height);
    void record(const PostCamera& camera, SDL_GPUTexture* scene, const Surfaces& seen);
    void forget() { fresh = false; }
    // Hand out the picture of the last frame once, or nothing when that frame recorded none.
    SDL_GPUTexture* recall() { return std::exchange(fresh, false) ? picture.get() : nullptr; }

  private:
    static constexpr Uint32 levels = 5;
    ScreenPass shrink;
    SamplerHandle nearest, linear;
    TextureHandle picture;
    bool fresh{};
};
} // namespace rpc::gpu
