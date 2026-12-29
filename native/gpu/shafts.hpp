#pragma once

#include "gpu/screen_pass.hpp"
#include "gpu/skyline.hpp"
#include "gpu/targets.hpp"
#include "graphics/beams.hpp"
#include "graphics/frame.hpp"
#include "graphics/view_rays.hpp"

namespace rpc::gpu {
// What the film has to know about the scene to place light in the air in front of it.
struct Sight {
    const Frame& frame;
    ViewRays rays;
    Surfaces surfaces;
    std::array<Beam, Beams::limit> beams;
    int count;
    Skyline::Glow quarters; // the first one without lamps ends the list
};

// Draws the light cones in moist air and the glow of distant towns at half or full resolution.
class Shafts {
  public:
    Shafts() = default;
    // Throws std::runtime_error if a shader or texture is not available.
    void setup();
    // A size of zero releases the texture.
    void resize(Uint32 width, Uint32 height, bool fine = false);
    // Return the light with its depth in alpha, or nothing when the air stays dark.
    SDL_GPUTexture* draw(const Sight& sight) const;

  private:
    struct Draw {
        Vector3 right;
        int count;
        Vector3 up;
        float near;
        Vector3 forward;
        float shift;
        std::array<Beam, Beams::limit> beams;
        Skyline::Glow quarters;
    };
    static_assert(sizeof(Draw) == 48 + Beams::limit * sizeof(Beam) + sizeof(Skyline::Glow));

    ScreenPass program;
    SamplerHandle nearest;
    TextureHandle air;
};
} // namespace rpc::gpu
