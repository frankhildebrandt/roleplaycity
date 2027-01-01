#pragma once

#include "layers.hpp"
#include "mesh_handle.hpp"
#include "graphics/lit_windows.hpp"
#include "graphics/neon.hpp"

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
    // Painted geometry has its triangles sorted by layer. Other meshes stay whole.
    void divide(const LayerSizes& sizes);
    bool has(Layer layer) const { return start(layer) < end(layer); }
    std::vector<LitWindow> windows; // painted windows that throw light on what stands in front of them
    NeonSearch neons;               // tubes and panels that light everything around them
    uint32_t bytes() const { return storage; }
    bool valid() const { return (sharedVertices ? sharedVertices : &vertices)->get() != nullptr; }
    explicit operator bool() const { return valid(); }
    void draw(SDL_GPURenderPass* pass, uint32_t instances = 1) const { draw(pass, instances, 0, count); }
    void draw(SDL_GPURenderPass* pass, Layer layer) const { draw(pass, 1, start(layer), end(layer)); }

  private:
    uint32_t start(Layer layer) const { return layer == Layer::solid ? 0 : ends[static_cast<size_t>(layer) - 1]; }
    uint32_t end(Layer layer) const { return ends[static_cast<size_t>(layer)]; }
    void draw(SDL_GPURenderPass* pass, uint32_t instances, uint32_t first, uint32_t end) const;

    LayerSizes ends{};
    MeshStorage vertices, indices;
    const MeshStorage* sharedVertices = nullptr;
    uint32_t count{}, morphOffset{}, storage{};
    bool person{};
    SDL_GPUIndexElementSize elementSize{SDL_GPU_INDEXELEMENTSIZE_16BIT};
};

// The caller owns both the original image and the returned texture.
SDL_GPUTexture* uploadTexture(Image image, bool srgb);

// All bytes of meshes and textures staged since the start.
uint64_t uploadedBytes();

// Submit before rendering newly loaded assets, including those created while batching.
void flushUploads();
// Call while the device is still valid, even if no frame has been rendered.
void shutdownMeshes();
} // namespace rpc::gpu
