#include "bounce.hpp"
#include "pipelines.hpp"
#include "view_points.hpp"

#include <algorithm>

namespace rpc::gpu {
void Bounce::setup() {
    resize(0, 0);
    measure = ScreenPass("bounce_shape.fs", lightFormat);
    shrink = ScreenPass("bounce_light.fs", lightFormat);
    gather = ScreenPass("bounce.fs", lightFormat);
    smooth = ScreenPass("bounce_blur.fs", lightFormat);
    nearest = clampSampler(SDL_GPU_FILTER_NEAREST);
    linear = clampSampler(SDL_GPU_FILTER_LINEAR);
}

void Bounce::resize(Uint32 width, Uint32 height) {
    rows = height;
    const auto w = std::max(1u, width / 4), h = std::max(1u, height / 4);
    for (auto* texture : {&shape, &light, &raw, &arriving}) {
        texture->reset();
        if (width) *texture = screenTexture(w, h, lightFormat);
    }
}

SDL_GPUTexture* Bounce::draw(const PostCamera& camera, SDL_GPUTexture* scene, const Surfaces& seen) const {
    if (!arriving || !seen.depth || !seen.albedo) return nullptr;
    struct alignas(16) Draw {
        ViewPoints points;
    };
    const Draw draw{{camera, rows}};
    const SDL_GPUTextureSamplerBinding picture[]{{scene, linear.get()}, {seen.albedo, linear.get()}},
        distance[]{{seen.depth, nearest.get()}},
        surfaces[]{{seen.depth, nearest.get()}, {shape.get(), nearest.get()}, {light.get(), linear.get()}},
        found[]{{raw.get(), nearest.get()}};
    const std::span<const std::byte> uniforms[]{uniform(draw)};
    const bool drawn = measure.draw(shape.get(), distance, uniforms) && shrink.draw(light.get(), picture, {}) &&
                       gather.draw(raw.get(), surfaces, uniforms) && smooth.draw(arriving.get(), found, {});
    return drawn ? arriving.get() : nullptr;
}
} // namespace rpc::gpu
