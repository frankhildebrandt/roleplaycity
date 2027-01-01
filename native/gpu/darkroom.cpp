#include "darkroom.hpp"
#include "pipelines.hpp"

#include <algorithm>
#include <cstddef>

namespace rpc::gpu {
void Darkroom::prepare() {
    if (print) return;
    start = ScreenPass("expose.fs", lightFormat);
    add = ScreenPass("expose.fs", lightFormat, Blend::mix);
    print = ScreenPass("proof.fs", displayFormat);
    nearest = clampSampler(SDL_GPU_FILTER_NEAREST);
}

SDL_GPUTexture* Darkroom::open(Extent wanted) {
    prepare();
    if (!frame || size != wanted) {
        plates = {};
        frame = screenTexture(wanted.w, wanted.h, displayFormat);
        size = wanted;
    }
    return frame.get();
}

// A plate holds the mean of its frames, so a resting pixel keeps its value however many there are.
bool Darkroom::develop(SDL_GPUTexture* output, const Plate& plate, const Proof& proof, const Sight& sight) {
    auto& light = plates[std::clamp(plate.raster, 0, int(plates.size()) - 1)];
    const bool first = !light || plate.share >= 1;
    if (!light) light = screenTexture(size.w, size.h, lightFormat);
    const Vector4 share{first ? 1 : plate.share, 0, 0, 0};
    const SDL_GPUTextureSamplerBinding picture[]{{frame.get(), nearest.get()}};
    const std::span<const std::byte> amount[]{uniform(share)};
    if (!(first ? start : add).draw(light.get(), picture, amount)) return false;
    struct alignas(16) Draw {
        Proof proof;
        Vector2 scale;
        float focus, aperture;
        Uint32 glowing;
    };
    static_assert(sizeof(Draw) == 64 && offsetof(Draw, scale) == 40 && offsetof(Draw, aperture) == 52);
    const Draw draw{proof, sight.scale, sight.focus, sight.aperture, sight.glowing};
    const SDL_GPUTextureSamplerBinding inputs[]{{light.get(), nearest.get()},
                                                {sight.depth ? sight.depth : light.get(), nearest.get()}};
    const std::span<const std::byte> uniforms[]{uniform(draw)};
    return print.draw(output, inputs, uniforms);
}
} // namespace rpc::gpu
