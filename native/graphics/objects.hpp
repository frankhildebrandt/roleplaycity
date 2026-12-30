#pragma once

#include "cloth.hpp"
#include "frustum.hpp"
#include "glb.hpp"
#ifdef RPC_GPU
#include "gpu/mesh.hpp"
#endif
#include <raylib.h>

#include <array>
#include <cmath>
#include <unordered_map>

namespace rpc {
// One instance as the two uniform vectors read by world.vs.
struct Placement {
    Vector3 position;
    float scale;
    Quaternion rotation;

    Placement(Vector3 position, float yaw, float scale)
        : position(position), scale(scale), rotation{0, std::sin(yaw / 2), 0, std::cos(yaw / 2)} {}
    Placement(Vector3 position, float scale, Quaternion q)
        : position(position), scale(scale), rotation(QuaternionNormalize(q)) {}

    Vector3 apply(Vector3 p) const {
        return position + Vector3RotateByQuaternion(p * scale, rotation);
    }
};
static_assert(sizeof(Placement) == 2 * sizeof(Vector4));

// The GLB, uploaded meshes and texture cache are shared by all placements of one asset.
class StaticModel {
  public:
#ifdef RPC_GPU
    using Map = SDL_GPUTexture*;
#else
    using Map = Texture2D;
#endif
    enum MapKind { colorMap, normalMap, finishMap, mapCount };

    explicit StaticModel(const std::string& path, Cloth cloth = {});
    StaticModel(const StaticModel&) = delete;
    StaticModel& operator=(const StaticModel&) = delete;
    ~StaticModel();

    struct Part {
#ifdef RPC_GPU
        gpu::MeshBuffer mesh;
#else
        Mesh mesh{};
#endif
        Color tint = WHITE;
        Vector3 glow{}; // light that the surface emits at dusk, tinted by the texture
        bool doubleSided = false;
        Vector4 body{1, 0, 0, 0}; // roughness, metal, depth of the normal map, strength of the occlusion
        std::array<Map, mapCount> maps{};
        std::array<const cgltf_image*, mapCount> images{}; // still to be uploaded
    };
    struct Level {
        std::vector<Part> parts;
        Sphere bounds;
    };

    const Level& level(int index);
    bool prepare(int index, bool incremental);
    bool matches(int index, int count, int batches, int triangles) const;
    void release();

  private:
    Glb data;
    Cloth cloth;
    std::array<Level, 3> levels;
#ifdef RPC_GPU
    std::unordered_map<const cgltf_image*, gpu::MeshTexture> textures;
#else
    std::unordered_map<const cgltf_image*, Texture2D> textures;
#endif
    Map load(const cgltf_image& image);
};
} // namespace rpc
