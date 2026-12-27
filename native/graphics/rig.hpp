#pragma once

#include <raylib.h>

#include <array>
#include <string>
#include <vector>

struct cgltf_skin;
struct cgltf_primitive;

namespace rpc {
class SkinMesh {
  public:
    SkinMesh(const cgltf_primitive& part, const std::vector<float>& targets, int jointCount,
             const std::array<int, 2>& channels);
    SkinMesh(const SkinMesh&) = delete;
    SkinMesh& operator=(const SkinMesh&) = delete;
    ~SkinMesh();
    const Mesh& mesh() const { return gpu; }

  private:
    Mesh gpu{};
    std::array<unsigned int, 2> buffers{};
};

class Surface {
  public:
    explicit Surface(const std::string& path);
    Surface(const Surface&) = delete;
    Surface& operator=(const Surface&) = delete;
    ~Surface() { UnloadTexture(map); }
    Texture2D texture() const { return map; }

  private:
    Texture2D map;
};

class Pose {
  public:
    explicit Pose(const cgltf_skin& skin);
    void rotate(const std::string& joint, float pitch, float yaw, float roll);
    void upload(int location);

  private:
    struct Joint {
        std::string name;
        Vector3 pivot;
        int parent;
        Matrix rotation;
    };
    std::vector<Joint> joints;
    std::array<Matrix, 32> matrices{};
};
} // namespace rpc
