#pragma once

#include "cloth.hpp"
#include "cut.hpp"
#include "frustum.hpp"
#include "grid_indices.hpp"
#ifdef RPC_GPU
#include "gpu/mesh.hpp"
#endif

#include <raylib.h>

#include <cstdint>
#include <cstddef>
#include <memory>
#include <span>
#include <vector>

namespace rpc::world {
struct Journal;
}

namespace rpc {
class HeadField;
// Marks the vertices of plants in the second texture coordinate. Up to one less may tell more about them.
inline constexpr float foliage = -4;
inline bool isFoliage(Vector2 secondary) {
    return secondary.y <= foliage && secondary.y > foliage - 1;
}

class Geometry {
  public:
    struct Sample {
        float height;
        Color color;
        Vector2 uv, secondary;
    };

    struct TriangleColors {
        const Color first, second, third;
        explicit TriangleColors(uint32_t rgb);
        TriangleColors(uint32_t a, uint32_t b, uint32_t c);
        TriangleColors(Color a, Color b, Color c);
    };

    Geometry();
    Geometry(const Geometry&) = delete;
    Geometry& operator=(const Geometry&) = delete;
    ~Geometry();

    void box(Vector3 center, Vector3 size, uint32_t color, Vector3 rotation);
    void tube(Vector3 from, Vector3 to, float base, float tip, int sides, uint32_t color);
    void oval(Vector3 center, Vector3 radius, int sides, uint32_t color);
    void triangle(Vector3 a, Vector3 b, Vector3 c, uint32_t color);
    void triangle(Vector3 a, Vector3 b, Vector3 c, const TriangleColors& paint);
    // Copy local triangles [first, end) with a yaw in radians. Source colours are one-based palette slots.
    void stamp(const Geometry& source, double x, double y, double z, double yaw, std::span<const Color> palette,
               std::size_t first, std::size_t end);
    std::size_t vertexCount() const { return vertices.size(); }
    // Tell the shader where the wipers of a windscreen turn, see games/linden/vehicles/wipers.lua. Only panes in the
    // plane through the left pivot that leans back by this angle take the place in it.
    void windscreen(Vector3 pivot, float lean, float spacing, float reach);
    // A dark line on a level floor, at least as wide as a pixel. shaders/joints.glsl pales it instead of breaking it up.
    void joint(Vector3 center, float width, float depth, float darkness, float yaw);
    void wallUV(std::size_t first, float x, float y, float z, float w, float d);
    void smooth(float degrees, std::size_t from);
    // Bend a hat or a mask along with the changed head below it. The seat is its place and pitch on the head.
    void follow(const HeadField& field, Vector3 seat, float pitch);
    // Dent the sheet metal inside an ellipsoid. Panels are cut into pieces small enough to fold.
    void crumple(Vector3 center, Vector3 radius, Vector3 push);
    // Move everything inside a shape to another geometry. Both sides of the seam get a rim down to the inner plane.
    void cut(Geometry& part, const cut::Shape& shape);
    void particle(float x, float y, float z, float phase, float seed);
    void drop(Vector3 place, Vector3 speed, float phase, float life, Color look);
    void stream(Vector3 from, Vector3 to, Vector2 across, Vector2 way, Vector2 share);
    void grid(float x, float z, float step, int side, const std::vector<Sample>& samples,
              bool textured, bool skirt);
    bool plant(Vector3 base, float height, float flexibility, int key, float yaw);
    void grass(double x, double y, double z, double seed, double size, int count,
               uint32_t first, uint32_t second, uint32_t third, uint32_t fourth);
    void fern(double x, double y, double z, double seed, double height,
              uint32_t first, uint32_t second, uint32_t third, uint32_t fourth);
    void still();
    void flag(std::size_t first, float x, float z);
    void hem(std::size_t first, float top, float heading, Cloth::Kind kind = Cloth::hem);
    void card(Vector3 root, float height, float yaw, int layer, float reach, float middle);
    static void clearPlants();
    static void clearPlant(int key);
    static bool planted(int key);
    std::size_t triangles() const { return gridIndices.triangles(vertices.size()); }
    // Any thread may prepare the buffers. Only the one that owns the graphics device can upload them.
    void prepare();
    // What the graphics card will get, as a single number. Two equal meshes look the same.
    uint64_t fingerprint();
    void upload();
    void release();
    // While the world is being baked, every new geometry notes its calls and never reaches the graphics card.
    static inline bool noting = false;
    std::unique_ptr<world::Journal> journal;
#ifdef RPC_GPU
    std::size_t bytes() const { return buffer.bytes(); }
    const gpu::MeshBuffer& mesh() const { return buffer; }
#else
    // Include both UV streams in the budget even when one buffer is absent.
    std::size_t bytes() const {
        return std::size_t(gpu.vertexCount) * (2 * sizeof(Vector3) + 2 * sizeof(Vector2) + sizeof(Color));
    }
    const Mesh& mesh() const { return gpu; }
#endif
    const Sphere& bounds() const { return sphere; }

  private:
    friend struct GeometryProbe;
    void clear();
    template <class Mark> void hang(std::size_t first, Mark mark);
    void vertex(Vector3 point, Vector3 normal, Color color);
    void halve(std::size_t triangle, int edge);
    void add(const cut::Piece& piece);
    void keep(std::size_t from, std::size_t to);
    void rim(const cut::Piece& piece, const cut::Shape& shape);
    void quad(Vector3 a, Vector3 b, Vector3 c, Vector3 d, uint32_t color);
#ifdef RPC_GPU
    gpu::MeshBuffer buffer;
#else
    Mesh gpu{};
#endif
    struct Root {
        Vector3 base{};
        float height = 0, flexibility = 0, sine = 0, cosine = 1;
        std::size_t first = 0;
        int key = 0;
    } root;
    float sway = 0;
    Sphere sphere;
#ifdef RPC_GPU
    // Everything the graphics card needs besides the vertices themselves.
    struct Prepared {
        std::vector<uint32_t> order;
        gpu::LayerSizes sizes{};
        std::vector<LitWindow> windows;
    };
    std::unique_ptr<Prepared> prepared;
#endif
    GridIndices gridIndices;
    std::vector<Vector3> vertices;
    std::vector<Vector3> normals;
    std::vector<Color> colors;
    std::vector<Vector2> uv, secondary;
};
} // namespace rpc
