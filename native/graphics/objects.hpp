#pragma once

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
    explicit StaticModel(const std::string& path);
    StaticModel(const StaticModel&) = delete;
    StaticModel& operator=(const StaticModel&) = delete;
    ~StaticModel();

    struct Part {
#ifdef RPC_GPU
        gpu::MeshBuffer mesh;
        Color tint = WHITE;
        SDL_GPUTexture* texture{};
#else
        Mesh mesh{};
        Color tint = WHITE;
        Texture2D texture{};
#endif
        Vector3 glow{}; // light that the surface emits at dusk, tinted by the texture
        bool doubleSided = false;
        const cgltf_image* image{};
    };
    struct Level {
        std::vector<Part> parts;
        Sphere bounds;
    };

    const Level& level(int index);
    bool prepare(int index, bool incremental);
    void release();

  private:
    Glb data;
    std::array<Level, 3> levels;
#ifdef RPC_GPU
    std::unordered_map<const cgltf_image*, gpu::MeshTexture> textures;
    SDL_GPUTexture* load(const cgltf_image& image);
#else
    std::unordered_map<const cgltf_image*, Texture2D> textures;
    Texture2D load(const cgltf_image& image);
#endif
};
} // namespace rpc
