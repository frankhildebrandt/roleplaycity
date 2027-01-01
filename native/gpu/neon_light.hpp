#pragma once

#include "gpu/handle.hpp"
#include "gpu/lamp.hpp"
#include "graphics/draw_list.hpp"
#include "graphics/lamps.hpp"
#include "graphics/neon.hpp"

#include <span>
#include <vector>

namespace rpc::gpu {
// Draws the light of glowing tubes and letters into the slices of a volume, see shaders/neon.fs.
class NeonLight {
  public:
    explicit NeonLight(SDL_GPUTextureFormat format);

    // The lit letters of the last frame. They belong to no mesh.
    static std::vector<Neon>& letters();

    // Remember all lights in the scenery. Where the game has placed a lamp of the same colour, that one is enough.
    void gather(const DrawList& scenery, Vector3 origin, const Lamps& lamps);
    void clear() { neons.clear(); }
    bool empty() const { return neons.empty(); }
    void upload() const { buffer.fill(std::as_bytes(std::span(neons))); }
    void draw(SDL_GPURenderPass* pass, int slice) const;

  private:
    static constexpr size_t limit = 4096;

    PipelineHandle pipeline;
    StorageBuffer buffer;
    std::vector<Neon> neons;
};
} // namespace rpc::gpu
