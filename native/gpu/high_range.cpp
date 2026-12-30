#include "high_range.hpp"
#include "display.hpp"
#include "mac_headroom.hpp"
#include "pipelines.hpp"

#include <SDL3/SDL.h>

#include <algorithm>
#include <cmath>

namespace rpc::gpu {
namespace {
// Two doublings make a lamp shine without dazzling, even if the display could go further.
constexpr float mostDoublings = 2;

float headroomOf(SDL_Window* window) {
#ifdef __APPLE__
    return macHeadroom(window);
#else
    return SDL_GetFloatProperty(SDL_GetWindowProperties(window), SDL_PROP_WINDOW_HDR_HEADROOM_FLOAT, 1);
#endif
}
} // namespace

void HighRange::measure(SDL_Window* window) {
    white = SDL_GetFloatProperty(SDL_GetWindowProperties(window), SDL_PROP_WINDOW_SDR_WHITE_LEVEL_FLOAT, 1);
    const float next = headroomOf(window);
    if (next == headroom) return;
    headroom = next;
    const bool fits = next > 1 && SDL_WindowSupportsGPUSwapchainComposition(
                                      device(), window, SDL_GPU_SWAPCHAINCOMPOSITION_HDR_EXTENDED_LINEAR);
    supported = fits ? next : 1;
}

void HighRange::prepare() {
    if (pass) return;
    pass = ScreenPass("present.fs", lightFormat);
    nearest = clampSampler(SDL_GPU_FILTER_NEAREST);
}

bool HighRange::draw(SDL_GPUTexture* output, SDL_GPUTexture* canvas) const {
    const Draw draw{white, marked ? std::min(mostDoublings, std::log2(supported)) : 0};
    const SDL_GPUTextureSamplerBinding inputs[]{{canvas, nearest.get()}};
    const std::span<const std::byte> uniforms[]{uniform(draw)};
    return pass.draw(output, inputs, uniforms);
}

void HighRange::release() {
    *this = {};
}
} // namespace rpc::gpu
