#include "film.hpp"

namespace rpc::gpu {
void Film::setup() {
    scene.reset();
    w = h = 0;
    print = ScreenPass("film.fs", displayFormat);
    linear = clampSampler(SDL_GPU_FILTER_LINEAR);
}

// The efficient renderer needs none of these textures, so release them when it takes over.
void Film::resize(Uint32 width, Uint32 height) {
    if (!settings.hdr) width = height = 0;
    if (w == width && h == height) return;
    scene.reset();
    w = h = 0;
    if (!width) return;
    scene = screenTexture(width, height, lightFormat);
    w = width;
    h = height;
}

void Film::develop(SDL_GPUTexture* output) const {
    const SDL_GPUTextureSamplerBinding inputs[]{{scene.get(), linear.get()}};
    print.draw(output, inputs, {});
}
} // namespace rpc::gpu
