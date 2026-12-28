#include "bloom.hpp"
#include "pipelines.hpp"

#include <raylib.h>

#include <algorithm>

namespace rpc::gpu {
void Bloom::setup() {
    chain = {};
    down = ScreenPass("bloom_down.fs", lightFormat);
    up = ScreenPass("bloom_up.fs", lightFormat, true);
    linear = clampSampler(SDL_GPU_FILTER_LINEAR);
}

void Bloom::resize(Uint32 width, Uint32 height) {
    chain = {};
    if (!width) return;
    for (int i = 0; i < levels; ++i)
        chain[i] = screenTexture(std::max(1u, width >> (i + 2)), std::max(1u, height >> (i + 2)), lightFormat);
}

void Bloom::pass(const ScreenPass& program, SDL_GPUTexture* from, SDL_GPUTexture* to, float value) const {
    const SDL_GPUTextureSamplerBinding inputs[]{{from, linear.get()}};
    const Vector4 parameter{value, 0, 0, 0};
    const std::span<const std::byte> uniforms[]{uniform(parameter)};
    program.draw(to, inputs, uniforms);
}

SDL_GPUTexture* Bloom::spread(SDL_GPUTexture* light, float threshold) const {
    pass(down, light, chain[0].get(), threshold);
    for (int i = 1; i < levels; ++i)
        pass(down, chain[i - 1].get(), chain[i].get(), 0);
    for (int i = levels - 1; i > 0; --i)
        pass(up, chain[i].get(), chain[i - 1].get(), 0.9f);
    return chain[0].get();
}
} // namespace rpc::gpu
