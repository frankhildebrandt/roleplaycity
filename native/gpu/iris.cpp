#include "iris.hpp"
#include "pipelines.hpp"

namespace rpc::gpu {
void Iris::setup() {
    prepare(false);
    measure = ScreenPass("meter.fs", lightFormat);
    settle = ScreenPass("iris.fs", lightFormat);
    linear = clampSampler(SDL_GPU_FILTER_LINEAR);
    nearest = clampSampler(SDL_GPU_FILTER_NEAREST);
}

void Iris::prepare(bool wanted) {
    if (wanted == bool(meter)) return;
    forget();
    meter = wanted ? screenTexture(16, 9, lightFormat) : nullptr;
    for (auto& texture : memory)
        texture = wanted ? screenTexture(1, 1, lightFormat) : nullptr;
}

SDL_GPUTexture* Iris::adapt(SDL_GPUTexture* light, const Frame& frame, float seconds) {
    if (!meter) return nullptr;
    const SDL_GPUTextureSamplerBinding scene[]{{light, linear.get()}};
    if (!measure.draw(meter.get(), scene, {})) return nullptr;
    auto* before = memory[current].get();
    current = 1 - current;
    const SDL_GPUTextureSamplerBinding inputs[]{{meter.get(), nearest.get()},
                                                {before, nearest.get()}};
    const Vector4 passed{known ? seconds : -1.0f, 0, 0, 0};
    const std::span<const std::byte> uniforms[]{uniform(frame), uniform(passed)};
    known = settle.draw(memory[current].get(), inputs, uniforms);
    return known ? memory[current].get() : nullptr;
}
} // namespace rpc::gpu
