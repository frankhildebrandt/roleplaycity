#pragma once

#include "gpu/handle.hpp"
#include "gpu/lamp.hpp"
#include "graphics/frame.hpp"
#include "graphics/marks.hpp"

#include <optional>

namespace rpc::gpu {
// Footprints and tyre marks. They darken or brighten the finished ground, found again by its depth, so stairs and
// slopes need no geometry of their own.
class Tracks {
  public:
    // What the pass needs from the scene.
    struct Ground {
        const Frame& frame;
        SDL_GPUTextureSamplerBinding noise;
        SDL_GPUTexture* depth;
        Vector2 depthScale; // see Haze
    };

    Tracks();
    void show(bool wanted) { shown = wanted; }
    void add(const Mark& mark);
    void draw(SDL_GPUTexture* light, const Ground& ground);

  private:
    bool publish();

    PipelineHandle pipeline;
    SamplerHandle nearest;
    Marks marks;
    std::optional<StorageBuffer> buffer;
    bool shown = false, changed = false;
};
} // namespace rpc::gpu
