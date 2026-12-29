#pragma once

#include <raylib.h>

#include "gpu/screen_pass.hpp"
#include "graphics/post_camera.hpp"

namespace rpc::gpu {
// Shadows of fine objects that the shadow map cannot resolve. A quality of zero turns them off.
struct Contacts {
    Vector3 light{}; // direction to the sun, seen from the camera
    int quality = 0;
};

// Finds corners, folds and gaps that receive less light from their surroundings, at half the size of the scene.
class Occlusion {
  public:
    Occlusion() = default;
    // Throws std::runtime_error if a shader or texture is not available.
    void setup();
    // A size of zero releases the textures.
    void resize(Uint32 width, Uint32 height);
    // Return the open share, its depth and the contact shadow, or nothing when the scene has no depth.
    SDL_GPUTexture* draw(const PostCamera& camera, SDL_GPUTexture* depth, const Contacts& contacts) const;

  private:
    struct alignas(16) Draw {
        Vector4 lens;
        Vector2 depth;
        float focal;
        int probes;
        Vector3 light;
    };

    ScreenPass gather, smooth;
    SamplerHandle nearest;
    TextureHandle raw, open;
    Uint32 rows{};
};
} // namespace rpc::gpu
