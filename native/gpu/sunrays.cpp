#include "sunrays.hpp"
#include "pipelines.hpp"

#include <SDL3/SDL_log.h>

#include <algorithm>
#include <stdexcept>

namespace rpc::gpu {
Sunrays::Sunrays()
    : march("sunrays.fs", lightFormat), smooth("bounce_blur.fs", lightFormat),
      blend("sunrays_blend.fs", lightFormat, Blend::veil),
      nearest(clampSampler(SDL_GPU_FILTER_NEAREST)) {}

void Sunrays::show(bool wanted) {
    shown = wanted;
    if (wanted) return;
    raw.reset();
    air.reset();
    half = {};
}

bool Sunrays::resize(Extent wanted) {
    if (air && half == wanted) return true;
    air.reset();
    try {
        raw = screenTexture(wanted.w, wanted.h, lightFormat);
        air = screenTexture(wanted.w, wanted.h, lightFormat);
    } catch (const std::runtime_error& error) {
        SDL_LogWarn(SDL_LOG_CATEGORY_GPU, "Sunrays: %s", error.what());
        return false;
    }
    half = wanted;
    return true;
}

// Under water the caustics take over, and a closed sky lets no rays through.
void Sunrays::draw(SDL_GPUTexture* light, Extent size, const Morning& morning) {
    const auto& frame = morning.frame;
    if (!shown || !morning.depth || frame.fogDistance < 0 || frame.weather.x >= 1) return;
    if (!resize({std::max(1u, size.w / 2), std::max(1u, size.h / 2)})) return;
    struct {
        Vector3 right;
        float near;
        Vector3 up;
        float shift;
        Vector4 forward;
    } const view{morning.rays.right, morning.rays.depth.x, morning.rays.up, morning.rays.depth.y,
                 {morning.rays.forward.x, morning.rays.forward.y, morning.rays.forward.z, 0}};
    const Vector4 scale{morning.rays.depth.x, morning.rays.depth.y, 0, 0};
    const SDL_GPUTextureSamplerBinding depth{morning.depth, nearest.get()};
    const SDL_GPUTextureSamplerBinding sky[]{depth, morning.daylight[0], morning.daylight[1], morning.daylight[2]};
    const std::span<const std::byte> marching[]{uniform(frame), uniform(view)};
    const SDL_GPUTextureSamplerBinding staggered[]{{raw.get(), nearest.get()}};
    if (!march.draw(raw.get(), sky, marching) || !smooth.draw(air.get(), staggered, {})) return;
    const SDL_GPUTextureSamplerBinding seen[]{{air.get(), nearest.get()}, depth};
    const std::span<const std::byte> blending[]{uniform(frame), uniform(scale)};
    blend.draw(light, seen, blending);
}
} // namespace rpc::gpu
