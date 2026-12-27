#pragma once

#include "glb.hpp"
#include <raylib.h>

#include <array>
#include <unordered_map>

namespace rpc {
// The GLB, uploaded meshes and texture cache are shared by all placements of one asset.
class StaticModel {
  public:
    explicit StaticModel(const std::string& path);
    StaticModel(const StaticModel&) = delete;
    StaticModel& operator=(const StaticModel&) = delete;
    ~StaticModel();

    void draw(Material material, int level, const std::vector<Matrix>& transforms);
    void release();

  private:
    struct Part {
        Mesh mesh{};
        Color tint = WHITE;
        Texture2D texture{};
        bool doubleSided = false;
    };

    Glb data;
    std::array<std::vector<Part>, 3> levels;
    std::unordered_map<const cgltf_image*, Texture2D> textures;
    Texture2D load(const cgltf_image& image);
    void prepare(int level);
};
} // namespace rpc
