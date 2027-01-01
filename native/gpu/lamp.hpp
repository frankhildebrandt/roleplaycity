#pragma once

#include "gpu/display.hpp"

#include <cstddef>
#include <memory>
#include <span>

namespace rpc::gpu {
template <auto release> struct LampRelease {
    void operator()(auto* value) const { release(device(), value); }
};

template <class T, auto release> using LampHandle = std::unique_ptr<T, LampRelease<release>>;

// A buffer that shaders read, with the memory to fill it from.
class StorageBuffer {
  public:
    explicit StorageBuffer(Uint32 size);
    void stage(std::span<const std::byte> bytes) const;
    void copy(SDL_GPUCopyPass* pass, Uint32 size) const;
    // Stage and copy in a pass of its own.
    void fill(std::span<const std::byte> bytes) const;
    SDL_GPUBuffer* get() const { return buffer.get(); }

  private:
    LampHandle<SDL_GPUBuffer, SDL_ReleaseGPUBuffer> buffer;
    LampHandle<SDL_GPUTransferBuffer, SDL_ReleaseGPUTransferBuffer> transfer;
};

// The lamp block changes every frame. Only a new selection needs the two-megabyte grid.
class LampBuffers {
    using Bytes = std::span<const std::byte>;

  public:
    LampBuffers(Bytes block, Bytes lists);
    void publish(Bytes block, Bytes lists) const { upload(commands(), block, lists); }
    SDL_GPUBuffer* entries() const { return lights.get(); }
    SDL_GPUBuffer* cells() const { return grid.get(); }

  private:
    void upload(SDL_GPUCommandBuffer* frame, Bytes block, Bytes lists) const;
    StorageBuffer lights, grid;
};

class LampAtlas {
  public:
    static constexpr auto format = SDL_GPU_TEXTUREFORMAT_D16_UNORM;
    LampAtlas(Uint32 extent, Uint32 layers);
    SDL_GPUTexture* texture() const { return depth.get(); }
    // Draw into one tile of a layer and keep the others.
    SDL_GPURenderPass* begin(int layer, const SDL_Rect& tile) const;
    // Start a layer anew and aim at one of its tiles after the other.
    SDL_GPURenderPass* clear(int layer) const;
    void aim(SDL_GPURenderPass* pass, const SDL_Rect& tile) const;

  private:
    LampHandle<SDL_GPUTexture, SDL_ReleaseGPUTexture> depth;
    LampHandle<SDL_GPUGraphicsPipeline, SDL_ReleaseGPUGraphicsPipeline> wipe;
};
} // namespace rpc::gpu
