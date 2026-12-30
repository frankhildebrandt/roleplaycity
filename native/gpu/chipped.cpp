#include "chipped.hpp"
#include "pipelines.hpp"
#include "view_points.hpp"

#include <SDL3/SDL_log.h>

#include <cstddef>
#include <stdexcept>

namespace rpc::gpu {
Chipped::Chipped() : pass("chipped.fs", lightFormat, Blend::veil), nearest(clampSampler(SDL_GPU_FILTER_NEAREST)) {}

void Chipped::show(bool wanted) {
    shown = wanted;
    if (!shown) before.reset();
}

// The pass moves light from one place to another, so it reads the picture as it was before.
bool Chipped::copy(SDL_GPUTexture* light, Extent size) try {
    if (!before || held != size) before = screenTexture(size.w, size.h, lightFormat);
    held = size;
    auto* copying = SDL_BeginGPUCopyPass(commands());
    if (!copying) return false;
    SDL_GPUTextureLocation from{}, to{};
    from.texture = light;
    to.texture = before.get();
    SDL_CopyGPUTextureToTexture(copying, &from, &to, size.w, size.h, 1, false);
    SDL_EndGPUCopyPass(copying);
    return true;
} catch (const std::runtime_error& error) {
    SDL_LogWarn(SDL_LOG_CATEGORY_GPU, "Chipped edges: %s", error.what());
    return false;
}

void Chipped::draw(SDL_GPUTexture* light, Extent size, const Masonry& masonry) {
    const auto& [camera, seen, noise] = masonry;
    if (!shown || !seen.depth || !seen.albedo || !copy(light, size)) return;
    const auto& turn = camera.rotation;
    struct alignas(16) Draw {
        ViewPoints points;
        alignas(16) Vector3 sideways;
        alignas(16) Vector3 upwards;
        alignas(16) Vector3 backwards;
        alignas(16) Vector3 eye;
    } const draw{{camera, size.h}, {turn.m0, turn.m4, turn.m8}, {turn.m1, turn.m5, turn.m9}, {turn.m2, turn.m6, turn.m10}, camera.eye};
    static_assert(offsetof(Draw, sideways) == 32 && offsetof(Draw, eye) == 80 && sizeof(Draw) == 96);
    const SDL_GPUTextureSamplerBinding inputs[]{
        {seen.depth, nearest.get()}, {before.get(), nearest.get()}, {seen.albedo, nearest.get()}, noise};
    const std::span<const std::byte> uniforms[]{uniform(draw)};
    pass.draw(light, inputs, uniforms);
}
} // namespace rpc::gpu
