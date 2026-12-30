#include "slice_planes.hpp"

#include <stdexcept>
#include <string>

namespace rpc::gpu {
namespace {
template <class T> T checked(T value, const char* operation) {
    if (!value) throw std::runtime_error(std::string("GPU volume: ") + operation + ": " + SDL_GetError());
    return value;
}
} // namespace

TextureHandle squareTexture(SDL_GPUTextureFormat format, SDL_GPUTextureUsageFlags usage, Uint32 side,
                            Uint32 slices) {
    SDL_GPUTextureCreateInfo info{};
    info.type = slices == 1 ? SDL_GPU_TEXTURETYPE_2D : SDL_GPU_TEXTURETYPE_3D;
    info.format = format;
    info.usage = usage;
    info.width = info.height = side;
    info.layer_count_or_depth = slices;
    info.num_levels = 1;
    info.sample_count = SDL_GPU_SAMPLECOUNT_1;
    return TextureHandle(checked(SDL_CreateGPUTexture(device(), &info), "create texture"));
}

SlicePlanes::SlicePlanes(SDL_GPUTextureFormat format, Uint32 side) : side(side) {
    for (auto& plane : planes)
        plane = squareTexture(format, SDL_GPU_TEXTUREUSAGE_COLOR_TARGET, side);
}

SDL_GPURenderPass* SlicePlanes::begin(SDL_GPUCommandBuffer* command, SDL_FColor empty) const {
    SDL_GPUColorTargetInfo targets[count]{};
    for (int i = 0; i < count; ++i) {
        auto& target = targets[i];
        target.texture = planes[i].get();
        target.clear_color = empty;
        target.load_op = SDL_GPU_LOADOP_CLEAR;
        target.store_op = SDL_GPU_STOREOP_STORE;
        target.cycle = true;
    }
    return checked(SDL_BeginGPURenderPass(command, targets, count, nullptr), "begin slice pass");
}

void SlicePlanes::store(SDL_GPUCommandBuffer* command, SDL_GPUTexture* volume, int first) const {
    auto* pass = checked(SDL_BeginGPUCopyPass(command), "copy slices");
    for (int i = 0; i < count; ++i) {
        SDL_GPUTextureLocation from{}, to{};
        from.texture = planes[i].get();
        to.texture = volume;
        to.z = static_cast<Uint32>(first + i);
        SDL_CopyGPUTextureToTexture(pass, &from, &to, side, side, 1, to.z == 0);
    }
    SDL_EndGPUCopyPass(pass);
}
} // namespace rpc::gpu
