#include "shafts.hpp"
#include "pipelines.hpp"

#include <algorithm>
#include <cmath>

namespace rpc::gpu {
namespace {
// Everything about the glow that is the same for all pixels. Moist air and low clouds return more of it, and rain and fog
// swallow it on the way to the eye.
Skyline::Glow seenFrom(const Frame& frame, Skyline::Glow quarters) {
    const auto [clouds, rain, fog, wetness] = frame.weather;
    const float moist = 0.25f + 0.5f * clouds + 0.8f * rain + 1.3f * fog;
    const float swallowed = 0.0002f + 0.0005f * rain + 0.004f * fog * fog * fog;
    for (auto& quarter : quarters) {
        quarter.center = quarter.center - frame.eye;
        quarter.radius *= quarter.radius;
        const float fade = std::exp(-Vector3Length(quarter.center) * swallowed);
        quarter.light = quarter.light * (0.0011f * moist * fade * quarter.radius * frame.skySun.w);
    }
    return quarters;
}
} // namespace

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
    if (!air || (!sight.count && !sight.quarters[0].lamps) || !sight.surfaces.depth) return nullptr;
    const auto& rays = sight.rays;
    const Draw draw{rays.right, sight.count, rays.up, rays.depth.x, rays.forward, rays.depth.y, sight.beams,
                    seenFrom(sight.frame, sight.quarters)};
    const SDL_GPUTextureSamplerBinding inputs[]{{sight.surfaces.depth, nearest.get()}};
    const std::span<const std::byte> uniforms[]{uniform(sight.frame), uniform(draw)};
    return program.draw(air.get(), inputs, uniforms) ? air.get() : nullptr;
}
} // namespace rpc::gpu
