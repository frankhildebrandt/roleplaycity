#pragma once

#include "gpu/lamp.hpp"
#include "gpu/neon_light.hpp"
#include "gpu/slice_planes.hpp"
#include "graphics/draw_list.hpp"
#include "graphics/lit_windows.hpp"

#include <array>
#include <optional>
#include <vector>

namespace rpc::gpu {
// The light that lit windows throw on pavements, cars and people, and the daylight that clear panes let into rooms. It
// fills a volume on the lower layers of the skylight grid, see shaders/windows.fs. The layers above hold the light of
// neon tubes, see shaders/neon.fs. The volume is baked together with the visible sky and costs one lookup in the scene
// for each of the two.
class WindowLight {
  public:
    static constexpr int side = 288, layers = 20, neonLayers = 24;
    static constexpr int firstNeon = SkylightGrid::height - neonLayers; // their part of the baking comes last

    WindowLight();
    void show(bool lamps, bool daylight);
    // Remember the windows and tubes of everything that the cover pass has collected.
    void gather(const DrawList& scenery, Vector3 origin, const Lamps& known);
    // The height map of the sky tells which side of a clear pane lies outside.
    void bake(int target, int slice, SDL_GPUTexture* fromAbove);
    SDL_GPUTexture* texture(int current) const { return volumes ? volumes->light[current].get() : nothing.get(); }
    void publish(Frame& frame, int current) const {
        const bool ready = volumes && volumes->filled[current];
        frame.windowGlow = ready && lamps ? 1.0f : 0.0f;
        frame.windowDay = ready && daylight ? 1.0f : 0.0f;
        frame.neon = ready && lamps && volumes->neon[current] ? 1.0f : 0.0f;
    }

  private:
    struct Volumes {
        Volumes();
        SlicePlanes planes;
        std::array<TextureHandle, 2> light;
        std::array<bool, 2> filled{}, neon{};
    };
    static constexpr size_t limit = 8192;

    template <class Draw> void bake(SDL_GPUTexture* volume, int layer, Draw draw);
    void draw(SDL_GPURenderPass* pass, int slice, SDL_GPUTexture* fromAbove) const;

    PipelineHandle pipeline;
    NeonLight neon;
    SamplerHandle sampler;
    StorageBuffer buffer;
    TextureHandle nothing;
    std::optional<Volumes> volumes;
    bool lamps = false, daylight = false;
    std::vector<LitWindow> windows;
};
} // namespace rpc::gpu
