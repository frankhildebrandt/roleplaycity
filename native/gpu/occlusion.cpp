#include "occlusion.hpp"

#include <algorithm>
#include <cstddef>

namespace rpc::gpu {
namespace {
constexpr auto format = SDL_GPU_TEXTUREFORMAT_R16G16B16A16_FLOAT;
}

void Occlusion::setup() {
    resize(0, 0);
    gather = ScreenPass("occlusion.fs", format);
    smooth = ScreenPass("occlusion_blur.fs", format);
    nearest = clampSampler(SDL_GPU_FILTER_NEAREST);
}

void Occlusion::resize(Uint32 width, Uint32 height) {
    raw.reset();
    open.reset();
    rows = height;
    if (!width) return;
    const auto w = std::max(1u, width / 2), h = std::max(1u, height / 2);
    raw = screenTexture(w, h, format);
    open = screenTexture(w, h, format);
}

SDL_GPUTexture* Occlusion::draw(const PostCamera& camera, SDL_GPUTexture* depth, const Contacts& contacts) const {
    if (!open || !depth) return nullptr;
    const auto& lens = camera.projection;
    const Draw draw{{1 / lens.m0, 1 / lens.m5, lens.m8 / lens.m0, lens.m9 / lens.m5},
                    {lens.m14, lens.m10},
                    0.5f * lens.m5 * float(rows),
                    6 * contacts.quality,
                    contacts.light};
    static_assert(offsetof(Draw, probes) == 28 && offsetof(Draw, light) == 32 && sizeof(Draw) == 48);
    const SDL_GPUTextureSamplerBinding scene[]{{depth, nearest.get()}}, found[]{{raw.get(), nearest.get()}};
    const std::span<const std::byte> uniforms[]{uniform(draw)};
    return gather.draw(raw.get(), scene, uniforms) && smooth.draw(open.get(), found, {}) ? open.get() : nullptr;
}
} // namespace rpc::gpu
