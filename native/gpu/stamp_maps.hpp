#pragma once

#include "gpu/handle.hpp"
#include "gpu/lamp.hpp"
#include "graphics/frame.hpp"
#include "graphics/stamps.hpp"

namespace rpc::gpu {
// Paints one kind of stamp as seen from above. Colours add up, alpha keeps the strongest stamp.
class StampPass {
  public:
    StampPass(const char* vertex, const char* fragment, Uint32 capacity);
    // The place holds the corner of the map and its size in metres. Without stamps the layer stays as it is.
    bool draw(SDL_GPUTexture* maps, Uint32 layer, Vector4 place, float time, std::span<const std::byte> stamps,
              Uint32 count) const;

  private:
    bool publish(std::span<const std::byte> stamps) const;

    PipelineHandle pipeline;
    StorageBuffer buffer;
};

// The ground around the camera as a map with a layer for each kind of stamp, painted anew in every frame. All shaders of
// the scene read it as a single texture.
class StampMaps {
  public:
    static constexpr Uint32 side = 768;
    static constexpr float span = 64; // metres

    StampMaps();
    // Without a life the stamp lasts for the next frame only.
    void add(const Tread& tread) { treads.add(tread); }
    void add(const Ripple& ripple) { ripples.add(ripple); }
    // Paint the layers for this frame and tell it where they lie. Without grass nothing can be trodden down.
    void draw(Frame& frame, bool grass);
    SDL_GPUTexture* texture() const { return maps.get(); }

  private:
    // Plants also need the map of the last frame to know how far they moved.
    enum Layer : Uint32 { trodden, troddenBefore, water, count };

    template <class Stamp> Vector4 paint(const StampPass& pass, Uint32 layer, Stamps<Stamp>& stamps, const Frame& frame);

    TextureHandle maps;
    Stamps<Tread> treads;
    Stamps<Ripple> ripples;
    StampPass trample, ruffle;
    Uint32 latest = troddenBefore;
};
} // namespace rpc::gpu
