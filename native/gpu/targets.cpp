#include "targets.hpp"
#include "canvas.hpp"
#include "swapchain.hpp"

#include <algorithm>
#include <stdexcept>
#include <utility>

namespace rpc::gpu {
namespace {
constexpr auto depthUsage = SDL_GPU_TEXTUREUSAGE_SAMPLER | SDL_GPU_TEXTUREUSAGE_DEPTH_STENCIL_TARGET;

TextureHandle attachment(Uint32 w, Uint32 h, SDL_GPUTextureFormat format, SDL_GPUTextureUsageFlags usage) {
    SDL_GPUTextureCreateInfo info{};
    info.type = SDL_GPU_TEXTURETYPE_2D;
    info.format = format;
    info.usage = usage;
    info.width = w;
    info.height = h;
    info.layer_count_or_depth = info.num_levels = 1;
    auto* texture = SDL_CreateGPUTexture(device(), &info);
    if (!texture) displayError("allocate scene attachment");
    return TextureHandle(texture);
}
} // namespace

Targets::Targets() {
    for (auto format : {SDL_GPU_TEXTUREFORMAT_D32_FLOAT, SDL_GPU_TEXTUREFORMAT_D16_UNORM}) {
        if (SDL_GPUTextureSupportsFormat(device(), format, SDL_GPU_TEXTURETYPE_2D, depthUsage)) {
            formats.depth = format;
            return;
        }
    }
    throw std::runtime_error("No sampleable depth format for the scene");
}

void Targets::resize(Pair& pair, Uint32 w, Uint32 h, bool withColor, bool withMotion) {
    const auto format = withColor ? formats.color : SDL_GPU_TEXTUREFORMAT_INVALID;
    if (pair.w == w && pair.h == h && pair.format == format && bool(pair.motion) == withMotion) return;
    Pair resized{};
    resized.depth = attachment(w, h, formats.depth, depthUsage);
    if (withColor)
        resized.color =
            attachment(w, h, format, SDL_GPU_TEXTUREUSAGE_SAMPLER | SDL_GPU_TEXTUREUSAGE_COLOR_TARGET);
    if (withMotion)
        resized.motion = attachment(w, h, motionFormat,
                                    SDL_GPU_TEXTUREUSAGE_SAMPLER | SDL_GPU_TEXTUREUSAGE_COLOR_TARGET);
    resized.w = w;
    resized.h = h;
    resized.format = format;
    pair = std::move(resized);
}

bool Targets::reflect(float elevation, Uint32 maxWidth) {
    const auto w = std::min(width(), maxWidth);
    if (!w) return false;
    resize(mirror, w, std::max(1u, w * gpu::height() / width()), true, false);
    height = elevation;
    drawing = true;
    return true;
}

Vector2 Targets::reflectionPlane() {
    valid = std::exchange(ready, false);
    const float content = mirror.format == lightFormat ? 2.0f : 1.0f;
    return {height, drawing ? -1.0f : valid ? content : 0.0f};
}

Target Targets::format(bool collectsLight) const {
    auto result = formats;
    if (!drawing) result.color = collectsLight ? lightFormat : displayFormat;
    if (drawing) result.motion = false;
    return result;
}

// The studio composites a person onto an already drawn 2D background.
SDL_GPURenderPass* Targets::begin(Vector3 eye, Matrix clip, SDL_GPUTexture* target, Extent size,
                                  bool preserve, const Target& written) {
    if (!commands() || pass) throw std::logic_error("Scene needs window.begin and no active scene");
    auto& pair = drawing ? mirror : target ? screen : direct;
    if (!drawing) resize(pair, size.w, size.h, false, written.motion);
    SDL_GPUColorTargetInfo colors[2]{};
    auto &color = colors[0], &motion = colors[1];
    color.texture = drawing ? mirror.color.get() : target ? target : canvas();
    color.load_op = preserve ? SDL_GPU_LOADOP_LOAD : SDL_GPU_LOADOP_CLEAR;
    motion.texture = pair.motion.get();
    motion.load_op = SDL_GPU_LOADOP_CLEAR;
    color.store_op = motion.store_op = SDL_GPU_STOREOP_STORE;
    SDL_GPUDepthStencilTargetInfo z{};
    z.texture = pair.depth.get();
    z.load_op = SDL_GPU_LOADOP_CLEAR;
    z.clear_depth = 0;
    z.store_op = drawing ? SDL_GPU_STOREOP_DONT_CARE : SDL_GPU_STOREOP_STORE;
    z.stencil_load_op = SDL_GPU_LOADOP_DONT_CARE;
    z.stencil_store_op = SDL_GPU_STOREOP_DONT_CARE;
    sceneInk(eye, clip, color.texture, z.texture, formats.samples, nullptr, formats.depth, written.color);
    pass.reset(SDL_BeginGPURenderPass(commands(), colors, written.motion ? 2 : 1, &z));
    if (!pass) displayError("begin scene");
    return pass.get();
}

void Targets::finish() {
    if (!pass) throw std::logic_error("No active scene to finish");
    pass.reset();
    sceneInk({}, {}, nullptr, nullptr, SDL_GPU_SAMPLECOUNT_1);
    ready = std::exchange(drawing, false);
}
} // namespace rpc::gpu
