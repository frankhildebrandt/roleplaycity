#pragma once

#include "mesh_handle.hpp"

#include <cstddef>

namespace rpc::gpu {
uint32_t uploadSize(uint64_t bytes);

// One mapped slice of the current upload page. Finish writing before copying any part of it.
class MeshTransfer {
  public:
    explicit MeshTransfer(uint32_t bytes);
    MeshTransfer(const MeshTransfer&) = delete;
    MeshTransfer& operator=(const MeshTransfer&) = delete;
    ~MeshTransfer() { unmap(); }

    std::byte* data() const { return mapped; }
    MeshStorage buffer(SDL_GPUBufferUsageFlags usage, uint32_t bytes, uint32_t start = 0);
    SDL_GPUTexture* texture(const SDL_GPUTextureCreateInfo& info);

  private:
    std::byte* mapped;
    uint32_t offset;
    void unmap();
};
} // namespace rpc::gpu
