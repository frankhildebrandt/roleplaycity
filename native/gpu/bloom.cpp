#include "bloom.hpp"
#include "pipelines.hpp"

#include <raylib.h>

#include <algorithm>

namespace rpc::gpu {
void Bloom::setup() {
    chain = {};
    down = ScreenPass("bloom_down.fs", lightFormat);
    up = ScreenPass("bloom_up.fs", lightFormat, Blend::add);
    linear = clampSampler(SDL_GPU_FILTER_LINEAR);
}

void Bloom::resize(Uint32 width, Uint32 height, bool fine) {
    chain = {};
    if (!width) return;
    first = fine ? 0 : 1;
    for (int i = first; i < levels; ++i)
        chain[i] = screenTexture(std::max(1u, width >> (i + 1)), std::max(1u, height >> (i + 1)), lightFormat);
}

void Bloom::pass(const ScreenPass& program, SDL_GPUTexture* from, SDL_GPUTexture* to, float value) const {
    const SDL_GPUTextureSamplerBinding inputs[]{{from, linear.get()}};
    const Vector4 parameter{value, 0, 0, 0};
    const std::span<const std::byte> uniforms[]{uniform(parameter)};
    program.draw(to, inputs, uniforms);
}

SDL_GPUTexture* Bloom::spread(SDL_GPUTexture* light, float threshold) const {
    pass(down, light, chain[first].get(), threshold);
    for (int i = first + 1; i < levels; ++i)
        pass(down, chain[i - 1].get(), chain[i].get(), 0);
    for (int i = levels - 1; i > first; --i)
        pass(up, chain[i].get(), chain[i - 1].get(), 0.9f);
    return chain[first].get();
}
} // namespace rpc::gpu
