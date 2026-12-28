#pragma once

#include "mesh_handle.hpp"

#include <raylib.h>
#include <span>
#include <vector>

namespace rpc::gpu {
class MeshBuffer {
  public:
    MeshBuffer() = default;
    // Borrow raylib's CPU arrays only while packing the transfer buffer.
    explicit MeshBuffer(const Mesh& mesh, std::span<const float> joints = {},
                        std::span<const std::vector<float>> morphs = {});
    static SDL_GPUVertexInputState input(bool person);
    bool foliage{};
    bool valid() const { return vertices.get() != nullptr; }
    explicit operator bool() const { return valid(); }
    void draw(SDL_GPURenderPass* pass, uint32_t instances = 1) const;

  private:
    MeshStorage vertices, indices;
    uint32_t count{}, morphOffset{};
    bool person{};
};

// The caller owns both the original image and the returned texture.
SDL_GPUTexture* uploadTexture(Image image, bool srgb);

// Submit before rendering newly loaded assets, including those created while batching.
void flushUploads();
// Call while the device is still valid, even if no frame has been rendered.
void shutdownMeshes();
} // namespace rpc::gpu
