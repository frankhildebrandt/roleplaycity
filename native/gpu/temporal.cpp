#include "temporal.hpp"
#include "pipelines.hpp"

#include <algorithm>
#include <cmath>
#include <cstddef>
#include <utility>

namespace rpc::gpu {
namespace {
// Eight bits would swallow the small steps of a slow average.
constexpr auto format = SDL_GPU_TEXTUREFORMAT_R16G16B16A16_FLOAT;

// Radical inverse, which spreads the first few shifts evenly over a pixel.
float halton(Uint32 index, Uint32 base) {
    float result = 0, share = 1;
    for (; index; index /= base) {
        share /= float(base);
        result += share * float(index % base);
    }
    return result;
}
} // namespace

void Temporal::setup() {
    resize(0, 0);
    collect = ScreenPass("temporal.fs", format);
    linear = clampSampler(SDL_GPU_FILTER_LINEAR);
    nearest = clampSampler(SDL_GPU_FILTER_NEAREST);
}

void Temporal::resize(Uint32 width, Uint32 height) {
    if (w == width && h == height) return;
    for (auto& picture : pictures) picture.reset();
    w = h = 0;
    fresh = true;
    if (!width) return;
    for (auto& picture : pictures) picture = screenTexture(width, height, format);
    w = width;
    h = height;
}

// A scene smaller than the picture needs more frames until every pixel had a sample close to its centre.
Vector2 Temporal::advance(Uint32 width, Uint32 height) {
    const float growth = std::max(1.0f, float(w) * float(h) / (float(width) * float(height)));
    const auto phases = Uint32(std::ceil(8 * growth));
    patience = 10 * growth;
    step = (step + 1) % phases;
    shift = {(2 * halton(step + 1, 2) - 1) / float(width), (2 * halton(step + 1, 3) - 1) / float(height)};
    return shift;
}

SDL_GPUTexture* Temporal::draw(const Frame& frame) {
    static_assert(offsetof(Draw, patience) == 8 && offsetof(Draw, fresh) == 12 && sizeof(Draw) == 16);
    auto &history = pictures[0], &next = pictures[1];
    if (!next || !frame.motion || !frame.depth) return frame.picture;
    const Draw draw{{0.5f * shift.x, 0.5f * shift.y}, patience, fresh};
    const SDL_GPUTextureSamplerBinding inputs[]{{frame.picture, nearest.get()},
                                                {history.get(), linear.get()},
                                                {frame.motion, nearest.get()},
                                                {frame.depth, nearest.get()}};
    const std::span<const std::byte> uniforms[]{uniform(draw)};
    fresh = !collect.draw(next.get(), inputs, uniforms);
    if (fresh) return frame.picture;
    std::swap(history, next);
    return history.get();
}
} // namespace rpc::gpu
