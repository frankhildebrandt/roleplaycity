#include "film.hpp"
#include "pipelines.hpp"

#include <cmath>
#include <cstddef>

namespace rpc::gpu {
void Film::setup() {
    scene.reset();
    w = h = 0;
    print = ScreenPass("film.fs", displayFormat);
    bloom.setup();
    linear = clampSampler(SDL_GPU_FILTER_LINEAR);
}

// The textures depend on the chosen effects, so the next frame creates them again.
void Film::configure(const FilmSettings& next) {
    if (settings == next) return;
    settings = next;
    w = h = 0;
}

// The efficient renderer needs none of these textures, so release them when it takes over.
void Film::resize(Uint32 width, Uint32 height) {
    if (!settings.hdr) width = height = 0;
    if (width && w == width && h == height) return;
    scene.reset();
    bloom.resize(0, 0);
    w = h = 0;
    if (!width) return;
    scene = screenTexture(width, height, lightFormat);
    if (settings.bloom) bloom.resize(width, height);
    w = width;
    h = height;
}

void Film::develop(SDL_GPUTexture* output, const Frame& frame) const {
    Draw draw;
    static_assert(offsetof(Draw, bloom) == 36 && sizeof(Draw) == 48);
    if (settings.grading) draw.grade = mood;
    SDL_GPUTexture* glow = scene.get();
    if (settings.bloom) {
        // A sunlit wall stays below the threshold by day, a lit sign rises above it at night.
        glow = bloom.spread(scene.get(), std::lerp(3.2f, 1.3f, frame.skySun.w));
        draw.bloom = 0.14f;
    }
    const SDL_GPUTextureSamplerBinding inputs[]{{scene.get(), linear.get()}, {glow, linear.get()}};
    const std::span<const std::byte> uniforms[]{uniform(draw)};
    print.draw(output, inputs, uniforms);
}
} // namespace rpc::gpu
