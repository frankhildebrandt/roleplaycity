#pragma once

#include "applique.hpp"
#include "sheer_map.hpp"

#include <raylib.h>
#ifdef RPC_GPU
#include "gpu/mesh.hpp"
#include <raymath.h>
#endif

#include <array>
#include "outfit_lod.hpp"
#include <cstddef>
#include <memory>
#include <optional>
#include <string>
#include <tuple>
#include <utility>
#include <vector>

struct cgltf_skin;
struct cgltf_mesh;

namespace rpc {
// Dye and material of the main cloth, the trim, the accents, the fittings and the four applique places.
// A material of zero keeps the cut.
using SkinZones = std::array<Vector4, 8>;

constexpr int jointLimit = 56;
constexpr std::size_t morphCount = 4;
// The animated targets by channel, the blink first. Weighted targets in closing let the lids of an altered eye meet.
struct MorphChannels {
    std::array<int, morphCount> targets;
    std::vector<std::pair<std::size_t, float>> closing;
};
struct FigureShape;
struct TorsoShape;
struct ShirtFit;
struct BodyShape;
namespace hair {
struct Tufts;
}

class ArmRoom;
class Cinch;
class HipRoom;
class JacketPanel;
class LapFit;
class Pose;
class SkinMesh {
    struct Picking {
        int body, part;
        std::vector<float> positions, uv, joints, weights;
        std::vector<unsigned short> indices;
        Vector3 place(int vertex, const Matrix* matrices) const;
    };
    std::unique_ptr<Picking> pickData;
    std::unique_ptr<JacketPanel> panel;
    std::unique_ptr<HipRoom> outline;
    std::unique_ptr<ArmRoom> shoulder;
    std::unique_ptr<LapFit> seat;
    std::unique_ptr<Cinch> grip;
    std::optional<float> looseWidth;
    bool aboveKnee{};
    float skirtWidth{};
    float lowest{};
    Silhouette outer;
    std::unique_ptr<BodyShape> source;
    void upload(Mesh& data, std::vector<float>& joints, std::vector<unsigned short>& indices,
                const std::array<std::vector<float>, 2 * morphCount>& deltas);

  public:
    SkinMesh(const cgltf_mesh& mesh, std::vector<float> targets, int jointCount,
             const MorphChannels& channels, TorsoShape shape, ShirtFit fit, FigureShape figure, int pickPart,
             const Appliques& appliques = {}, bool keepShape = false, BodyLod* lod = nullptr, bool simplify = false);
    SkinMesh(hair::Tufts& tufts, std::vector<unsigned short>& indices);
    std::tuple<float, int, int, int> pick(Pose& pose, float x, float y, float z, float dx, float dy, float dz,
                                          float limit, bool skin) const;
    std::tuple<bool, float, float, float, float, float, float> locate(Pose& pose, int face, int u, int v) const;
    const JacketPanel* front() const { return panel.get(); }
    const HipRoom* hips() const { return outline.get(); }
    const ArmRoom* shoulders() const { return shoulder.get(); }
    const LapFit* lap() const { return seat.get(); }
    const Cinch* cinch() const { return grip.get(); }
    bool hangs() const { return seat != nullptr; }
    bool shortened() const { return aboveKnee; }
    // Half the width of a hanging skirt at the height of a bag in the hand, in metres.
    float flare() const { return skirtWidth; }
    // Only shirts know how far their hem ends above the pelvis, in metres.
    float hem() const { return lowest; }
    const Silhouette& silhouette() const { return outer; }
    // Only parts of a figure with body hair keep their triangles in memory.
    const BodyShape* shape() const { return source.get(); }
    std::optional<float> drapeWidth() const { return looseWidth; }
    SkinMesh(const SkinMesh&) = delete;
    ~SkinMesh();
    SkinMesh& operator=(const SkinMesh&) = delete;
#ifdef RPC_GPU
    const gpu::MeshBuffer& mesh(bool distant = false) const;
    int distantTriangles() const;
    int triangles() const { return originalTriangles; }
    bool lodReady() const { return !topology.valid() || topology.wait_for(std::chrono::seconds(0)) == std::future_status::ready; }

  private:
    gpu::MeshBuffer buffer;
    int originalTriangles{};
    BodyLod topology;
    mutable std::unique_ptr<gpu::MeshBuffer> reduced;
#else
    const Mesh& mesh() const { return gpu; }

  private:
    Mesh gpu{};
    std::array<unsigned int, 2 * morphCount> buffers{};
#endif
};

class InkCanvas;
class Surface {
#ifdef RPC_GPU
    using Map = gpu::MeshTexture;
#else
    struct Map {
        Texture2D texture{};
        ~Map() { UnloadTexture(texture); }
    };
#endif
    std::shared_ptr<Map> map = std::make_shared<Map>();
    std::shared_ptr<Map> sheet;
    void upload(Image image, int body, const std::string& code);

  public:
    explicit Surface(const std::string& path);
    Surface(int body, const std::string& ink);
    // The same cloth, with the layers below it on the sampler for patterns.
    Surface(const Surface& cloth, SheerMap& below);
    Surface(const std::string& path, int body, const std::string& code);
    Surface(const std::string& path, int body, const std::string& code, const InkCanvas& layers,
            const InkCanvas& draft, bool pending);
    // Release the decoded skins kept for the pending tattoos of an open studio.
    static void forget();
    // Other surfaces can still share this map, for example when lining a sheer garment.
    void release() {
        map.reset();
        sheet.reset();
    }
    Surface(const Surface&) = delete;
    Surface& operator=(const Surface&) = delete;

    // Share only the atlas handle so a skin outliving the Lua swatch keeps its sampler valid.
    void patterns(const Surface& atlas) { sheet = atlas.map; }
#ifdef RPC_GPU
    SDL_GPUTexture* texture() const { return map ? map->get() : nullptr; }
    SDL_GPUTexture* patternMap() const { return sheet ? sheet->get() : nullptr; }
#else
    Texture2D texture() const { return map ? map->texture : Texture2D{}; }
    unsigned int patternMap() const { return sheet ? sheet->texture.id : 0; }
#endif
};

class Pose {
  public:
    explicit Pose(const cgltf_skin& skin);
    std::size_t index(const std::string& name) const;
    void rotate(const std::string& joint, float pitch, float yaw, float roll);
    void turn(const std::string& joint, float pitch, float yaw, float roll);
    std::tuple<float, float, float, float> orientation(const std::string& joint) const;
    void blend(const std::string& joint, float x, float y, float z, float w, float weight);
    std::tuple<float, float, float> pivot(const std::string& joint) const;
    std::size_t size() const { return joints.size(); }
    Vector3 pivot(std::size_t joint) const { return joints.at(joint).pivot; }
    std::tuple<float, float, float> point(const std::string& joint, float x, float y, float z);
    // Place a point of the bind pose and return the turn of its joint as a quaternion.
    std::tuple<float, float, float, float, float, float, float> frame(const std::string& joint, float x, float y,
                                                                      float z);
    // Move points of the bind pose with their four weighted joints, like the vertex shader.
    std::vector<Vector3> carry(const std::vector<float>& positions, const std::vector<float>& bones,
                               const std::vector<float>& weights);
    std::vector<int> parents() const;
    const auto& transforms() {
        update();
        return matrices;
    }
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
    void update();
};
} // namespace rpc
