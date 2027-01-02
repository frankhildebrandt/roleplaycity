#pragma once

#include <raylib.h>

#include <array>
#include <cstdint>
#include <string>
#include <vector>

namespace rpc::overlaps {
// Several scans side by side share the cores.
extern unsigned threads;

// A part is whatever one drawing call or one material of a model has made.
struct Face {
    std::array<Vector3, 3> corners;
    Color color;
    uint32_t part;
    bool twoSided;
};

// The faces of a cell or a model around its own origin. Parts count from zero.
struct Shape {
    std::vector<Face> faces;
    uint32_t parts = 0;
};

struct Place {
    double x = 0, y = 0, z = 0;
    float yaw = 0, scale = 1;
    bool model = false;
};

struct Settings {
    // Two faces closer than this may share their depth on the screen. A whole millimetre stays clear across a street.
    float gap = 0.0001f;
    // Two surfaces that cross at a smaller angle cut each other in a long ragged line.
    float grazing = 12;
    // Parts that only touch are fine.
    float touch = 0.002f;
};

enum class Kind : uint8_t { flicker, twin, graze, pierce };

// Everything that two parts do to each other in the same way.
struct Finding {
    // The largest pieces. One of them has to be in sight.
    struct Spot {
        Vector3 point, out;
        float size;
        bool bothSides;
    };
    Kind kind;
    uint32_t meshes[2], parts[2];
    Color colors[2];
    // Square metres for faces in one plane, otherwise metres of the line where they cross.
    float size = 0;
    // How far the smaller side reaches through the other part. The gap between faces in one plane.
    float depth = 0;
    // One of both faces is a floor wherever they cross, so something stands in it.
    bool standing = false;
    BoundingBox box;
    std::vector<Spot> spots;
    // Filled in by Scene::look.
    bool seen = false;
    Vector3 eye{}, point{};
    float share = 0;
};

// Static scenery around a point. All coordinates are relative to it, so they keep their precision far from the centre.
class Scene {
  public:
    Scene(double x, double z) : x(x), z(z) {}
    // Returns the number of the placed mesh.
    uint32_t add(const Shape& mesh, const Place& place);
    std::size_t size() const { return faces.size(); }
    // Findings whose centre lies within this distance of the origin in x and z.
    std::vector<Finding> search(float half, const Settings& settings);
    // Look at every finding from the closest eyes that could see it.
    void look(std::vector<Finding>& findings, const std::vector<Vector3>& eyes, float reach);
    // Draw what the eye sees around the point. The two parts of the finding are coloured and a ring marks the spot.
    Image picture(const Finding& finding, Vector3 eye, Vector3 point, int width, int height);

  private:
    struct Solid {
        std::array<Vector3, 3> p;
        Vector3 normal;
        Color color;
        uint32_t mesh, part;
        bool twoSided, model;
    };
    struct Node {
        BoundingBox box;
        uint32_t first, count;
    };
    struct Hit {
        float distance;
        uint32_t face;
    };
    void prepare();
    void build(uint32_t node, uint32_t first, uint32_t count);
    template <class Visit> void overlapping(const BoundingBox& box, Visit visit) const;
    Hit cast(Vector3 from, Vector3 way, float reach, bool any) const;

    double x, z;
    uint32_t meshes = 0;
    std::vector<Solid> faces;
    std::vector<Node> nodes;
    std::vector<uint32_t> order;
};

// The finest level of an imported model. Glass and pictures of light are left out.
Shape loadModel(const std::string& path);
} // namespace rpc::overlaps
