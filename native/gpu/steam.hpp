#pragma once

#include "gpu/handle.hpp"
#include "graphics/frame.hpp"
#include "graphics/lamps.hpp"
#include "graphics/plumes.hpp"

#include <array>
#include <span>
#include <vector>

namespace rpc::gpu {
// What steam in the air needs from the scene around it.
struct Haze {
    const Frame& frame;
    const Lamps& lamps;
    std::span<const SDL_GPUTextureSamplerBinding> daylight; // see Samplers::daylight
    SDL_GPUTexture* depth;
    Vector2 depthScale; // the two terms that turn stored depth into metres, see ViewRays
};

// Soft clouds above chimneys and drains. They blend over the finished light of the scene and fade where a surface
// would cut them, so they need its depth as a texture.
class Steam {
  public:
    static constexpr size_t limit = 32;

    Steam();
    void show(bool wanted) { shown = wanted; }
    // Replace all sources. They fade in and out over the next frames.
    void rise(const std::vector<Plume>& sources) { wanted = plumesAt(sources); }
    void draw(SDL_GPUTexture* light, const Haze& haze);

  private:
    struct Draw {
        int lampCount;
        alignas(16) std::array<Plume, limit> plumes;
    };
    static_assert(sizeof(Draw) == 16 + limit * sizeof(Plume));

    // The nearest and largest plumes from far to near. Return how many there are.
    int select(Vector3 eye, std::array<Plume, limit>& selected) const;

    PipelineHandle pipeline;
    SamplerHandle nearest;
    Plumes wanted, plumes;
    bool shown = false;
};
} // namespace rpc::gpu
