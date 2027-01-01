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
    shrink = ScreenPass("bokeh_shrink.fs", lightFormat);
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
    for (auto& step : layers) step = {};
    result.reset();
    w = h = 0;
    if (!width) return;
    result = screenTexture(width, height, tones);
    w = width;
    h = height;
    prepare(0);
}

// Only a photograph with a wide lens needs the smaller steps.
void Bokeh::prepare(int step) {
    auto& wanted = layers[step];
    if (wanted.sharp) return;
    const auto part = Extent{std::max(1u, w >> (step + 1)), std::max(1u, h >> (step + 1))};
    for (auto* texture : {&wanted.sharp, &wanted.raw, &wanted.far, &wanted.near}) *texture = screenTexture(part.w, part.h, lightFormat);
    wanted.tiles = screenTexture((part.w + tile - 1) / tile, (part.h + tile - 1) / tile, lightFormat);
}

SDL_GPUTexture* Bokeh::draw(SDL_GPUTexture* picture, const Surfaces& seen, const Lens& lens) {
    if (!result || !seen.depth || !seen.motion) return picture;
    struct alignas(16) Draw {
        Vector2 depth;
        float focus;
        Uint32 tracked;
        float reach, aperture, coarse;
    };
    static_assert(sizeof(Draw) == 32);
    const float disc = lens.aperture * float(h), limit = 2.0f * tile;
    int step = 0;
    while (step < steps - 1 && 2 * disc > limit * float(1 << step)) ++step;
    for (int i = 1; i <= step; ++i) prepare(i);
    const auto coarse = float(1 << step);
    const float reach = disc > 0 ? std::min(4 * disc, limit * coarse) : lens.strength * std::min(widest * float(h), limit);
    const Draw draw{lens.depth, lens.focus, lens.tracked, reach, disc / reach, coarse};
    const Vector4 spread{0.5f * reach / coarse, disc > 0 ? 0.0f : 1.0f, 0, 0};
    const auto& [layer, tiles, raw, far, near] = layers[step];
    const SDL_GPUTextureSamplerBinding sharp[]{{picture, nearest.get()},
                                               {seen.depth, nearest.get()},
                                               {seen.motion, nearest.get()},
                                               {far.get(), linear.get()},
                                               {near.get(), linear.get()}},
        blurred[]{{layer.get(), nearest.get()}, {tiles.get(), nearest.get()}};
    const SDL_GPUTextureSamplerBinding points[]{{raw.get(), linear.get()}, {layer.get(), nearest.get()}};
    const auto light = std::span(blurred).first(1);
    const std::span<const std::byte> view[]{uniform(draw)}, radius[]{uniform(spread)};
    bool drawn = split.draw(layers[0].sharp.get(), std::span(sharp).first(3), view);
    for (int i = 1; i <= step; ++i) {
        const SDL_GPUTextureSamplerBinding larger[]{{layers[i - 1].sharp.get(), nearest.get()}};
        drawn = drawn && shrink.draw(layers[i].sharp.get(), larger, {});
    }
    drawn = drawn && measure.draw(tiles.get(), light, {}) && spreadFar.draw(raw.get(), light, radius) &&
            fill.draw(far.get(), points, radius) && spreadNear.draw(near.get(), blurred, radius) &&
            merge.draw(result.get(), sharp, view);
    return drawn ? result.get() : picture;
}
} // namespace rpc::gpu
