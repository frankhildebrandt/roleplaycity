#include "bokeh.hpp"
#include "pipelines.hpp"

#include <algorithm>

namespace rpc::gpu {
namespace {
// Radius of the largest disc as a share of the picture height.
constexpr float widest = 0.0125f;
// Pixels of a layer along a tile, see bokeh_reach.fs. Discs must not get wider.
constexpr Uint32 tile = 16;
} // namespace

void Bokeh::setup() {
    resize(0, 0);
    split = ScreenPass("bokeh_split.fs", lightFormat);
    measure = ScreenPass("bokeh_reach.fs", lightFormat);
    spreadFar = ScreenPass("bokeh_far.fs", lightFormat);
    fill = ScreenPass("bokeh_fill.fs", lightFormat);
    spreadNear = ScreenPass("bokeh_near.fs", lightFormat);
    print(displayFormat);
    nearest = clampSampler(SDL_GPU_FILTER_NEAREST);
    linear = clampSampler(SDL_GPU_FILTER_LINEAR);
}

void Bokeh::print(SDL_GPUTextureFormat format) {
    resize(0, 0);
    merge = ScreenPass("bokeh.fs", format);
    tones = format;
}

void Bokeh::resize(Uint32 width, Uint32 height) {
    if (w == width && h == height) return;
    for (auto* texture : {&layer, &tiles, &raw, &far, &near, &result}) texture->reset();
    w = h = 0;
    if (!width) return;
    const auto half = Extent{std::max(1u, width / 2), std::max(1u, height / 2)};
    for (auto* texture : {&layer, &raw, &far, &near}) *texture = screenTexture(half.w, half.h, lightFormat);
    tiles = screenTexture((half.w + tile - 1) / tile, (half.h + tile - 1) / tile, lightFormat);
    result = screenTexture(width, height, tones);
    w = width;
    h = height;
}

SDL_GPUTexture* Bokeh::draw(SDL_GPUTexture* picture, const Surfaces& seen, const Lens& lens) const {
    if (!result || !seen.depth || !seen.motion) return picture;
    struct alignas(16) Draw {
        Vector2 depth;
        float focus;
        Uint32 tracked;
        float reach;
    };
    static_assert(sizeof(Draw) == 32);
    const float reach = lens.strength * std::min(widest * float(h), 2.0f * tile);
    const Draw draw{lens.depth, lens.focus, lens.tracked, reach};
    const Vector4 disc{0.5f * reach, 0, 0, 0};
    const SDL_GPUTextureSamplerBinding sharp[]{{picture, nearest.get()},
                                               {seen.depth, nearest.get()},
                                               {seen.motion, nearest.get()},
                                               {far.get(), linear.get()},
                                               {near.get(), linear.get()}},
        blurred[]{{layer.get(), nearest.get()}, {tiles.get(), nearest.get()}};
    const SDL_GPUTextureSamplerBinding points[]{{raw.get(), linear.get()}, {layer.get(), nearest.get()}};
    const auto light = std::span(blurred).first(1);
    const std::span<const std::byte> view[]{uniform(draw)}, radius[]{uniform(disc)};
    const bool drawn = split.draw(layer.get(), std::span(sharp).first(3), view) &&
                       measure.draw(tiles.get(), light, {}) &&
                       spreadFar.draw(raw.get(), light, radius) && fill.draw(far.get(), points, radius) &&
                       spreadNear.draw(near.get(), blurred, radius) &&
                       merge.draw(result.get(), sharp, view);
    return drawn ? result.get() : picture;
}
} // namespace rpc::gpu
