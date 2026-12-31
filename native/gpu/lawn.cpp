#include "lawn.hpp"
#include "mesh_transfer.hpp"

#include <cstring>

namespace rpc::gpu {
// A new tile is rare and the whole map takes 225 KiB, so a fresh texture is the simplest way to update it.
void Lawn::fill(float x, float z, std::span<const LawnTiles::Sample> samples) {
    ground.fill(x, z, samples);
    const auto bytes = std::as_bytes(std::span(ground.samples()));
    MeshTransfer upload(uploadSize(bytes.size()));
    std::memcpy(upload.data(), bytes.data(), bytes.size());
    SDL_GPUTextureCreateInfo info{};
    info.type = SDL_GPU_TEXTURETYPE_2D;
    info.format = SDL_GPU_TEXTUREFORMAT_R32G32B32A32_FLOAT;
    info.usage = SDL_GPU_TEXTUREUSAGE_SAMPLER;
    info.width = info.height = LawnTiles::width;
    info.layer_count_or_depth = info.num_levels = 1;
    map.reset(upload.texture(info));
}
} // namespace rpc::gpu
