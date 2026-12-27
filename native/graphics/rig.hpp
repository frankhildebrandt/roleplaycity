#pragma once

#include <raylib.h>

#include <array>
#include <cstddef>
#include <string>
#include <tuple>
#include <vector>

struct cgltf_skin;
struct cgltf_primitive;

namespace rpc {
constexpr int jointLimit = 56;
constexpr std::size_t morphCount = 4;
using MorphChannels = std::array<int, morphCount>;

class SkinMesh {
  public:
    SkinMesh(const cgltf_primitive& part, const std::vector<float>& targets, int jointCount,
             const MorphChannels& channels);
    SkinMesh(const SkinMesh&) = delete;
    SkinMesh& operator=(const SkinMesh&) = delete;
    ~SkinMesh();
    const Mesh& mesh() const { return gpu; }

  private:
    Mesh gpu{};
    std::array<unsigned int, 2 * morphCount> buffers{};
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
    void turn(const std::string& joint, float pitch, float yaw, float roll);
    std::tuple<float, float, float> pivot(const std::string& joint) const;
    std::tuple<float, float, float> point(const std::string& joint, float x, float y, float z);
    Matrix matrix(const std::string& joint);
    void upload(int location);

  private:
    struct Joint {
        std::string name;
        Vector3 pivot;
        int parent;
        Matrix rotation;
    };
    std::vector<Joint> joints;
    std::array<Matrix, jointLimit> matrices{};
    bool dirty = true;
    std::size_t index(const std::string& name) const;
    void update();
};
} // namespace rpc
