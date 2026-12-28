#include "shafts.hpp"
#include "pipelines.hpp"

#include <algorithm>

namespace rpc::gpu {
void Shafts::setup() {
    air.reset();
    program = ScreenPass("shafts.fs", lightFormat);
    nearest = clampSampler(SDL_GPU_FILTER_NEAREST);
}

void Shafts::resize(Uint32 width, Uint32 height) {
    air.reset();
    if (width) air = screenTexture(std::max(1u, width / 2), std::max(1u, height / 2), lightFormat);
}

SDL_GPUTexture* Shafts::draw(const Sight& sight) const {
    if (!air || !sight.count || !sight.depth) return nullptr;
    const auto& rays = sight.rays;
    const Draw draw{rays.right, sight.count, rays.up, rays.depth.x, rays.forward, rays.depth.y, sight.beams};
    const SDL_GPUTextureSamplerBinding inputs[]{{sight.depth, nearest.get()}};
    const std::span<const std::byte> uniforms[]{uniform(sight.frame), uniform(draw)};
    return program.draw(air.get(), inputs, uniforms) ? air.get() : nullptr;
}
} // namespace rpc::gpu
