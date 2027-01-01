#include "mesh.hpp"
#include "mesh_transfer.hpp"

#include <algorithm>
#include <bit>
#include <cstring>
#include <limits>
#include <stdexcept>
#include <string>
#include <string_view>

namespace rpc::gpu {
namespace {
constexpr uint32_t pageSize = 8 * 1024 * 1024;

struct Batch {
    SDL_GPUCommandBuffer* commands{};
    SDL_GPUCopyPass* copy{};
    SDL_GPUTransferBuffer* transfer{};
    uint32_t capacity{}, used{};

    void endCopy() {
        if (copy) SDL_EndGPUCopyPass(std::exchange(copy, nullptr));
    }

    void release() {
        if (transfer) SDL_ReleaseGPUTransferBuffer(device(), std::exchange(transfer, nullptr));
        capacity = used = 0;
    }
} batch;
uint64_t uploaded = 0;

template <typename T> T checked(T result, const char* operation) {
    if (!result) throw std::runtime_error(std::string("GPU upload: ") + operation + ": " + SDL_GetError());
    return result;
}

// Expand decoded JPEGs straight into staging. Never reformat or unload the caller's image.
void pixels(Image image, std::byte* destination, uint32_t bytes) {
    if (image.format == PIXELFORMAT_UNCOMPRESSED_R8G8B8A8) {
        std::memcpy(destination, image.data, bytes);
    } else if (image.format == PIXELFORMAT_UNCOMPRESSED_R8G8B8) {
        const auto* rgb = static_cast<const unsigned char*>(image.data);
        auto* rgba = reinterpret_cast<Color*>(destination);
        for (uint32_t i = 0; i < bytes / 4; ++i, rgb += 3)
            rgba[i] = {rgb[0], rgb[1], rgb[2], 255};
    } else {
        auto* colors = LoadImageColors(image);
        if (!colors) throw std::runtime_error("Could not convert mesh texture");
        std::memcpy(destination, colors, bytes);
        UnloadImageColors(colors);
    }
}

// SDL 3.4's Vulkan mip generator shifts the short side down to zero on rectangular chains.
void mipmaps(SDL_GPUTexture* texture, const SDL_GPUTextureCreateInfo& info) {
    if (info.num_levels <= 1) return;
    batch.endCopy();
    if (std::bit_width(info.width) == std::bit_width(info.height) ||
        std::string_view(SDL_GetGPUDeviceDriver(device())) != "vulkan") {
        SDL_GenerateMipmapsForGPUTexture(batch.commands, texture);
        return;
    }
    SDL_GPUBlitInfo blit{};
    blit.load_op = SDL_GPU_LOADOP_DONT_CARE;
    blit.filter = SDL_GPU_FILTER_LINEAR;
    blit.source = {texture, 0, 0, 0, 0, info.width, info.height};
    for (uint32_t level = 1; level < info.num_levels; ++level) {
        blit.destination = {
            texture, level, 0, 0, 0, std::max(1u, info.width >> level), std::max(1u, info.height >> level)};
        SDL_BlitGPUTexture(batch.commands, &blit);
        blit.source = blit.destination;
    }
}
} // namespace

uint32_t uploadSize(uint64_t bytes) {
    if (!bytes || bytes > std::numeric_limits<uint32_t>::max() - 3)
        throw std::length_error("Invalid GPU upload size");
    return static_cast<uint32_t>(bytes);
}

// Append to unreferenced bytes. Only cycle at the start of a new submission.
MeshTransfer::MeshTransfer(uint32_t bytes) {
    if (!device()) throw std::logic_error("GPU upload requires an open device");
    bytes = (bytes + 3u) & ~3u;
    if (bytes > batch.capacity - batch.used) flushUploads();
    if (bytes > batch.capacity) {
        batch.release();
        const SDL_GPUTransferBufferCreateInfo info{SDL_GPU_TRANSFERBUFFERUSAGE_UPLOAD,
                                                   std::max(bytes, pageSize), 0};
        batch.transfer = checked(SDL_CreateGPUTransferBuffer(device(), &info), "allocate transfer buffer");
        batch.capacity = info.size;
    }
    if (!batch.commands)
        batch.commands = checked(SDL_AcquireGPUCommandBuffer(device()), "acquire command buffer");
    if (!batch.copy) batch.copy = checked(SDL_BeginGPUCopyPass(batch.commands), "begin copy pass");
    auto* base =
        checked(SDL_MapGPUTransferBuffer(device(), batch.transfer, batch.used == 0), "map transfer buffer");
    offset = batch.used;
    mapped = static_cast<std::byte*>(base) + offset;
    batch.used += bytes;
    uploaded += bytes;
}

void MeshTransfer::unmap() {
    if (mapped) SDL_UnmapGPUTransferBuffer(device(), batch.transfer);
    mapped = nullptr;
}

MeshStorage MeshTransfer::buffer(SDL_GPUBufferUsageFlags usage, uint32_t bytes, uint32_t start) {
    unmap();
    const SDL_GPUBufferCreateInfo info{usage, bytes, 0};
    MeshStorage storage(checked(SDL_CreateGPUBuffer(device(), &info), "create mesh buffer"));
    const SDL_GPUTransferBufferLocation source{batch.transfer, offset + start};
    const SDL_GPUBufferRegion destination{storage.get(), 0, bytes};
    SDL_UploadToGPUBuffer(batch.copy, &source, &destination, false);
    return storage;
}

SDL_GPUTexture* MeshTransfer::texture(const SDL_GPUTextureCreateInfo& info) {
    unmap();
    auto* texture = checked(SDL_CreateGPUTexture(device(), &info), "create texture");
    const SDL_GPUTextureTransferInfo source{batch.transfer, offset, info.width, info.height};
    const SDL_GPUTextureRegion target{texture, 0, 0, 0, 0, 0, info.width, info.height, 1};
    SDL_UploadToGPUTexture(batch.copy, &source, &target, false);
    mipmaps(texture, info);
    return texture;
}

SDL_GPUTexture* uploadTexture(Image image, bool srgb) {
    if (!IsImageValid(image) || image.format >= PIXELFORMAT_COMPRESSED_DXT1_RGB)
        throw std::invalid_argument("Expected an uncompressed mesh texture");
    SDL_GPUTextureCreateInfo info{};
    info.type = SDL_GPU_TEXTURETYPE_2D;
    info.format = srgb ? SDL_GPU_TEXTUREFORMAT_R8G8B8A8_UNORM_SRGB : SDL_GPU_TEXTUREFORMAT_R8G8B8A8_UNORM;
    info.usage = SDL_GPU_TEXTUREUSAGE_SAMPLER | SDL_GPU_TEXTUREUSAGE_COLOR_TARGET;
    info.width = static_cast<uint32_t>(image.width);
    info.height = static_cast<uint32_t>(image.height);
    info.layer_count_or_depth = 1;
    info.num_levels = static_cast<uint32_t>(std::bit_width(std::max(info.width, info.height)));
    const auto bytes = uploadSize(uint64_t(info.width) * info.height * 4);
    MeshTransfer upload(bytes);
    pixels(image, upload.data(), bytes);
    return upload.texture(info);
}

uint64_t uploadedBytes() {
    return uploaded;
}

void flushUploads() {
    if (!batch.commands) return;
    batch.endCopy();
    batch.used = 0;
    if (batch.capacity > pageSize) batch.release();
    checked(SDL_SubmitGPUCommandBuffer(std::exchange(batch.commands, nullptr)), "submit transfers");
}

void shutdownMeshes() {
    batch.endCopy();
    if (batch.commands) SDL_CancelGPUCommandBuffer(std::exchange(batch.commands, nullptr));
    batch.release();
    MeshStorage::shutdown();
    MeshTexture::shutdown();
}
} // namespace rpc::gpu
