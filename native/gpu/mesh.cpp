#include "mesh.hpp"
#include "mesh_transfer.hpp"

#include <algorithm>
#include <bit>
#include <cstddef>
#include <cstring>
#include <iterator>
#include <stdexcept>

namespace rpc::gpu {
namespace {
struct Vertex {
    Vector3 position;
    Vector2 uv;
    Vector3 normal;
    Color color;
    Vector2 secondary;
};

struct Person {
    Vertex base;
    Vector4 joints, weights;
};

struct Deltas {
    Vector3 morphs[8];
};

// Keep the first five inputs identical to world.vs. person.vs uses slot 6 for the last normal.
constexpr SDL_GPUVertexBufferDescription world{0, sizeof(Vertex), SDL_GPU_VERTEXINPUTRATE_VERTEX, 0};
constexpr SDL_GPUVertexBufferDescription skin[]{
    {0, sizeof(Person), SDL_GPU_VERTEXINPUTRATE_VERTEX, 0},
    {1, sizeof(Deltas), SDL_GPU_VERTEXINPUTRATE_VERTEX, 0},
};
constexpr SDL_GPUVertexAttribute attributes[]{
    {0, 0, SDL_GPU_VERTEXELEMENTFORMAT_FLOAT3, offsetof(Vertex, position)},
    {1, 0, SDL_GPU_VERTEXELEMENTFORMAT_FLOAT2, offsetof(Vertex, uv)},
    {2, 0, SDL_GPU_VERTEXELEMENTFORMAT_FLOAT3, offsetof(Vertex, normal)},
    {3, 0, SDL_GPU_VERTEXELEMENTFORMAT_UBYTE4_NORM, offsetof(Vertex, color)},
    {5, 0, SDL_GPU_VERTEXELEMENTFORMAT_FLOAT2, offsetof(Vertex, secondary)},
    {7, 0, SDL_GPU_VERTEXELEMENTFORMAT_FLOAT4, offsetof(Person, joints)},
    {8, 0, SDL_GPU_VERTEXELEMENTFORMAT_FLOAT4, offsetof(Person, weights)},
    {9, 1, SDL_GPU_VERTEXELEMENTFORMAT_FLOAT3, offsetof(Deltas, morphs[0])},
    {10, 1, SDL_GPU_VERTEXELEMENTFORMAT_FLOAT3, offsetof(Deltas, morphs[1])},
    {11, 1, SDL_GPU_VERTEXELEMENTFORMAT_FLOAT3, offsetof(Deltas, morphs[2])},
    {12, 1, SDL_GPU_VERTEXELEMENTFORMAT_FLOAT3, offsetof(Deltas, morphs[3])},
    {13, 1, SDL_GPU_VERTEXELEMENTFORMAT_FLOAT3, offsetof(Deltas, morphs[4])},
    {14, 1, SDL_GPU_VERTEXELEMENTFORMAT_FLOAT3, offsetof(Deltas, morphs[5])},
    {15, 1, SDL_GPU_VERTEXELEMENTFORMAT_FLOAT3, offsetof(Deltas, morphs[6])},
    {6, 1, SDL_GPU_VERTEXELEMENTFORMAT_FLOAT3, offsetof(Deltas, morphs[7])},
};

// Read either flat GLB floats or raylib vectors without type-punning the source arrays.
template <typename T> T read(const void* data, size_t i) {
    T result;
    std::memcpy(&result, static_cast<const std::byte*>(data) + i * sizeof(T), sizeof(T));
    return result;
}

Vertex vertex(const Mesh& mesh, size_t i) {
    return {read<Vector3>(mesh.vertices, i), mesh.texcoords ? read<Vector2>(mesh.texcoords, i) : Vector2{},
            read<Vector3>(mesh.normals, i), mesh.colors ? read<Color>(mesh.colors, i) : WHITE,
            mesh.texcoords2 ? read<Vector2>(mesh.texcoords2, i) : Vector2{}};
}

void pack(void* target, const Mesh& mesh, std::span<const float> joints,
          std::span<const std::vector<float>> morphs) {
    const auto size = static_cast<size_t>(mesh.vertexCount);
    if (joints.empty()) {
        auto* output = static_cast<Vertex*>(target);
        for (size_t i = 0; i < size; ++i)
            output[i] = vertex(mesh, i);
        return;
    }

    auto* output = static_cast<Person*>(target);
    for (size_t i = 0; i < size; ++i) {
        auto& person = output[i];
        person.base = vertex(mesh, i);
        person.joints = read<Vector4>(joints.data(), i);
        person.weights = read<Vector4>(mesh.boneWeights, i);
    }
    if (morphs.empty()) return;
    auto* out = reinterpret_cast<Deltas*>(output + size);
    for (size_t i = 0; i < size; ++i) {
        for (size_t j = 0; j < morphs.size(); ++j)
            out[i].morphs[j] = morphs[j].empty() ? Vector3{} : read<Vector3>(morphs[j].data(), i);
    }
}

// Garments and hair usually have no animated targets. Share one zero stream across all of them.
SDL_GPUBuffer* zeroMorphs(uint32_t bytes = 0) {
    static MeshStorage zeros;
    static uint32_t capacity;
    if (!bytes || (zeros.get() && capacity >= bytes)) return zeros.get();
    const auto size = std::bit_ceil(bytes);
    MeshTransfer upload(size);
    std::memset(upload.data(), 0, size);
    zeros = upload.buffer(SDL_GPU_BUFFERUSAGE_VERTEX, size);
    capacity = size;
    return zeros.get();
}

} // namespace

SDL_GPUVertexInputState MeshBuffer::input(bool person) {
    if (person) return {skin, std::size(skin), attributes, std::size(attributes)};
    return {&world, 1, attributes, 5};
}

MeshBuffer::MeshBuffer(const Mesh& mesh, std::span<const float> joints,
                       std::span<const std::vector<float>> morphs)
    : person(!joints.empty()) {
    if (!mesh.vertices || !mesh.normals || mesh.vertexCount <= 0 ||
        (mesh.indices ? mesh.triangleCount <= 0 : mesh.vertexCount % 3 != 0))
        throw std::invalid_argument("Invalid mesh vertex or index data");
    const auto size = uint64_t(mesh.vertexCount);
    auto vertexBytes = uploadSize(size * (person ? sizeof(Person) : sizeof(Vertex)));
    if (person) {
        if (size > 65535 || morphs.size() != std::size(Deltas{}.morphs) || joints.size() != size * 4 ||
            !mesh.boneWeights)
            throw std::invalid_argument("Invalid skin data");
        const auto bytes = uploadSize(size * sizeof(Deltas));
        for (const auto& channel : morphs)
            if (!channel.empty() && channel.size() != size * 3)
                throw std::invalid_argument("Invalid morph data");
        if (std::all_of(morphs.begin(), morphs.end(), [](const auto& channel) { return channel.empty(); })) {
            zeroMorphs(bytes);
            morphs = {};
        } else {
            morphOffset = vertexBytes;
            vertexBytes += bytes;
        }
    } else if (!morphs.empty()) {
        throw std::invalid_argument("Morphs require a skinned mesh");
    }

    const auto indexBytes =
        mesh.indices ? uploadSize(uint64_t(mesh.triangleCount) * 3 * sizeof(uint16_t)) : 0;
    MeshTransfer upload(uploadSize(uint64_t(vertexBytes) + indexBytes));
    pack(upload.data(), mesh, joints, morphs);
    if (mesh.indices) std::memcpy(upload.data() + vertexBytes, mesh.indices, indexBytes);
    vertices = upload.buffer(SDL_GPU_BUFFERUSAGE_VERTEX, vertexBytes);
    if (mesh.indices) indices = upload.buffer(SDL_GPU_BUFFERUSAGE_INDEX, indexBytes, vertexBytes);
    count = mesh.indices ? static_cast<uint32_t>(mesh.triangleCount) * 3
                         : static_cast<uint32_t>(mesh.vertexCount);
}

void MeshBuffer::draw(SDL_GPURenderPass* pass, uint32_t instances) const {
    const SDL_GPUBufferBinding vertex{vertices.get(), 0};
    if (!vertex.buffer || !instances) return;
    if (person) {
        const SDL_GPUBufferBinding bindings[]{vertex,
                                              {morphOffset ? vertex.buffer : zeroMorphs(), morphOffset}};
        SDL_BindGPUVertexBuffers(pass, 0, bindings, 2);
    } else {
        SDL_BindGPUVertexBuffers(pass, 0, &vertex, 1);
    }
    if (const SDL_GPUBufferBinding index{indices.get(), 0}; index.buffer) {
        SDL_BindGPUIndexBuffer(pass, &index, SDL_GPU_INDEXELEMENTSIZE_16BIT);
        SDL_DrawGPUIndexedPrimitives(pass, count, instances, 0, 0, 0);
    } else {
        SDL_DrawGPUPrimitives(pass, count, instances, 0, 0);
    }
}
} // namespace rpc::gpu
