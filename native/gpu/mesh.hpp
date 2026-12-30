#pragma once

#include "mesh_handle.hpp"
#include "graphics/lit_windows.hpp"

#include <raylib.h>
#include <span>
#include <vector>

namespace rpc::gpu {
class MeshBuffer {
  public:
    MeshBuffer() = default;
    // The alternate index buffer belongs to the same SkinMesh as its vertex source.
    MeshBuffer(const MeshBuffer& source, std::span<const unsigned short> triangles);
    // Borrow raylib's CPU arrays only while packing the transfer buffer.
    explicit MeshBuffer(const Mesh& mesh, std::span<const float> joints = {},
                        std::span<const std::vector<float>> morphs = {}, std::span<const uint32_t> order = {});
    static SDL_GPUVertexInputState input(bool person);
    // Mirrors, leaves, cards and panes stand at the end of the mesh in this order, because all need a pipeline of their own.
    enum class Range { all, opaque, mirrors, foliage, cards, panes };
    uint32_t mirrors{}, foliage{}, cards{}, panes{};
    std::vector<LitWindow> windows; // painted windows that throw light on what stands in front of them
    uint32_t bytes() const { return storage; }
    bool valid() const { return (sharedVertices ? sharedVertices : &vertices)->get() != nullptr; }
    explicit operator bool() const { return valid(); }
    void draw(SDL_GPURenderPass* pass, uint32_t instances = 1, Range range = Range::all) const;

  private:
    MeshStorage vertices, indices;
    const MeshStorage* sharedVertices = nullptr;
    uint32_t count{}, morphOffset{}, storage{};
    bool person{};
    SDL_GPUIndexElementSize elementSize{SDL_GPU_INDEXELEMENTSIZE_16BIT};
};

// The caller owns both the original image and the returned texture.
SDL_GPUTexture* uploadTexture(Image image, bool srgb);

// Submit before rendering newly loaded assets, including those created while batching.
void flushUploads();
// Call while the device is still valid, even if no frame has been rendered.
void shutdownMeshes();
} // namespace rpc::gpu
