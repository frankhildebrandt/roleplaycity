#include "rangefinder.hpp"
#include "swapchain.hpp"

#include <SDL3/SDL_log.h>

#include <stdexcept>

namespace rpc::gpu {
void Rangefinder::measure(SDL_GPUTexture* depth, Vector2 scale) {
    const auto at = std::exchange(place, {});
    if (!at || !depth) return;
    try {
        constexpr auto format = SDL_GPU_TEXTUREFORMAT_R32G32B32A32_FLOAT;
        if (!pass) pass = ScreenPass("range.fs", format);
        if (!nearest) nearest = clampSampler(SDL_GPU_FILTER_NEAREST);
        if (!dot) dot = screenTexture(1, 1, format);
        const SDL_GPUTextureSamplerBinding inputs[]{{depth, nearest.get()}};
        const Vector4 draw{at->x, at->y, scale.x, scale.y};
        const std::span<const std::byte> uniforms[]{uniform(draw)};
        if (pass.draw(dot.get(), inputs, uniforms)) metres = readPixel(dot.get()).x;
    } catch (const std::runtime_error& error) {
        SDL_LogWarn(SDL_LOG_CATEGORY_GPU, "Rangefinder: %s", error.what());
    }
}
} // namespace rpc::gpu
