#pragma once

#include <raylib.h>
#ifdef RPC_GPU
#include "gpu/mesh.hpp"
#include <raymath.h>
#endif

#include <array>
#include <cstddef>
#include <optional>
#include <string>
#include <tuple>
#include <vector>

struct cgltf_skin;
struct cgltf_primitive;

namespace rpc {
constexpr int jointLimit = 56;
constexpr std::size_t morphCount = 4;
using MorphChannels = std::array<int, morphCount>;
struct TorsoShape;

class SkinMesh {
  public:
    SkinMesh(const cgltf_primitive& part, const std::vector<float>& targets, int jointCount,
             const MorphChannels& channels, TorsoShape shape);
    SkinMesh(const SkinMesh&) = delete;
    SkinMesh& operator=(const SkinMesh&) = delete;
#ifdef RPC_GPU
    const gpu::MeshBuffer& mesh() const { return buffer; }

  private:
    gpu::MeshBuffer buffer;
#else
    ~SkinMesh();
    const Mesh& mesh() const { return gpu; }

  private:
    Mesh gpu{};
    std::array<unsigned int, 2 * morphCount> buffers{};
#endif
};

class Surface {
    void upload(Image image, int body, const std::string& code);

  public:
    explicit Surface(const std::string& path);
    Surface(int body, const std::string& ink);
    Surface(const std::string& path, int body, const std::string& code);
    Surface(const Surface&) = delete;
    Surface& operator=(const Surface&) = delete;

#ifdef RPC_GPU
    SDL_GPUTexture* texture() const { return map.get(); }

  private:
    gpu::MeshTexture map;
#else
    ~Surface() { UnloadTexture(map); }
    Texture2D texture() const { return map; }

  private:
    Texture2D map{};
#endif
};

class Pose {
  public:
    explicit Pose(const cgltf_skin& skin);
    void rotate(const std::string& joint, float pitch, float yaw, float roll);
    void turn(const std::string& joint, float pitch, float yaw, float roll);
    std::tuple<float, float, float, float> orientation(const std::string& joint) const;
    void blend(const std::string& joint, float x, float y, float z, float w, float weight);
    std::tuple<float, float, float> pivot(const std::string& joint) const;
    std::tuple<float, float, float> point(const std::string& joint, float x, float y, float z);
    Matrix matrix(const std::string& joint);
#ifdef RPC_GPU
    const std::array<float16, jointLimit>& palette();
#else
    void upload(int location);
#endif

  private:
    struct Joint {
        std::string name;
        Vector3 pivot;
        int parent;
        Matrix rotation;
        std::optional<Quaternion> overlay{};
    };
    std::vector<Joint> joints;
    std::array<Matrix, jointLimit> matrices{};
#ifdef RPC_GPU
    std::array<float16, jointLimit> columns{};
#endif
    bool dirty = true;
    std::size_t index(const std::string& name) const;
    void update();
};
} // namespace rpc
