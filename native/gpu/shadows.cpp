#include "shadows.hpp"
#include "display.hpp"

#include <memory>
#include <stdexcept>
#include <string>
#include <utility>

namespace rpc::gpu {
namespace {
template <class T> T checked(T value, const char* operation) {
    if (!value) throw std::runtime_error(std::string("GPU shadows: ") + operation + ": " + SDL_GetError());
    return value;
}

SDL_GPURenderPass* start(SDL_GPUCommandBuffer* command, SDL_GPUTexture* depth, int layer) {
    SDL_GPUDepthStencilTargetInfo target{};
    target.texture = depth;
    target.layer = static_cast<Uint8>(layer);
    target.clear_depth = 1;
    target.load_op = SDL_GPU_LOADOP_CLEAR;
    target.store_op = SDL_GPU_STOREOP_STORE;
    target.stencil_load_op = SDL_GPU_LOADOP_DONT_CARE;
    target.stencil_store_op = SDL_GPU_STOREOP_DONT_CARE;
    return checked(SDL_BeginGPURenderPass(command, nullptr, 0, &target), "begin depth pass");
}
} // namespace

// The studio can sample the array before the scene has drawn any cascades, even before window.begin().
Shadows::Shadows(int resolution) : cascades(resolution) {
    if (resolution <= 0) throw std::invalid_argument("Shadow resolution must be positive");
    if (!device()) throw std::logic_error("Shadows require a GPU device");
    SDL_GPUTextureCreateInfo info{};
    info.type = SDL_GPU_TEXTURETYPE_2D_ARRAY;
    info.usage = SDL_GPU_TEXTUREUSAGE_DEPTH_STENCIL_TARGET | SDL_GPU_TEXTUREUSAGE_SAMPLER;
    format = SDL_GPUTextureSupportsFormat(device(), SDL_GPU_TEXTUREFORMAT_D32_FLOAT, info.type, info.usage)
                 ? SDL_GPU_TEXTUREFORMAT_D32_FLOAT
                 : SDL_GPU_TEXTUREFORMAT_D16_UNORM;
    info.format = format;
    info.width = info.height = static_cast<Uint32>(resolution);
    info.layer_count_or_depth = cascadeCount;
    info.num_levels = 1;
    info.sample_count = SDL_GPU_SAMPLECOUNT_1;
    depth.reset(checked(SDL_CreateGPUTexture(device(), &info), "create depth array"));

    std::unique_ptr<SDL_GPUCommandBuffer, decltype(&SDL_CancelGPUCommandBuffer)> command(
        checked(SDL_AcquireGPUCommandBuffer(device()), "acquire command buffer"), SDL_CancelGPUCommandBuffer);
    for (int layer = 0; layer < cascadeCount; ++layer)
        SDL_EndGPURenderPass(start(command.get(), depth.get(), layer));
    checked(SDL_SubmitGPUCommandBuffer(command.release()), "clear depth array");
}

void Shadows::resize(int resolution) {
    if (!cascades.needsResize(resolution)) return;
    if (active) throw std::logic_error("Cannot resize an open shadow pass");
    Shadows next(resolution);
    std::swap(cascades, next.cascades);
    std::swap(depth, next.depth);
}

void Shadows::begin(int index, Vector3 focus, Vector3 direction, float span, float nearClip, float farClip) {
    if (index < 0 || index >= cascadeCount) throw std::out_of_range("Unknown shadow layer");
    auto* command = commands();
    if (!command || active) throw std::logic_error("Shadows require an active frame and no open shadow pass");
    active.reset(start(command, depth.get(), index));
    cascades.project(index, focus, direction, span, nearClip, farClip);
}

void Shadows::follow(int index, Vector3 focus, Vector3 direction, float span, float range) {
    begin(index, cascades.snap(focus, direction, span), direction, span, 80 - range, 80 + range);
}

void Shadows::finish() {
    if (!active) throw std::logic_error("No open shadow pass");
    active.reset();
}
} // namespace rpc::gpu
