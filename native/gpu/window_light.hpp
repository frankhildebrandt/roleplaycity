#pragma once

#include "gpu/lamp.hpp"
#include "gpu/slice_planes.hpp"
#include "graphics/draw_list.hpp"
#include "graphics/lit_windows.hpp"

#include <array>
#include <optional>
#include <vector>

namespace rpc::gpu {
// The light that lit windows throw on pavements, cars and people. It fills a volume on the lower layers of the skylight
// grid, see shaders/windows.fs. The volume is baked together with the visible sky and costs one lookup in the scene.
class WindowLight {
  public:
    static constexpr int side = 288, layers = 20;

    WindowLight();
    void show(bool wanted);
    // Remember the windows of everything that the cover pass has collected.
    void gather(const DrawList& scenery, Vector3 origin);
    void bake(int target, int slice);
    SDL_GPUTexture* texture(int current) const { return volumes ? volumes->light[current].get() : nothing.get(); }
    void publish(Frame& frame, int current) const { frame.windowGlow = volumes && volumes->filled[current] ? 1.0f : 0.0f; }

  private:
    struct Volumes {
        Volumes();
        SlicePlanes planes;
        std::array<TextureHandle, 2> light;
        std::array<bool, 2> filled{};
    };
    static constexpr size_t limit = 8192;

    void upload() const;

    PipelineHandle pipeline;
    StorageBuffer buffer;
    TextureHandle nothing;
    std::optional<Volumes> volumes;
    std::vector<LitWindow> windows;
};
} // namespace rpc::gpu
