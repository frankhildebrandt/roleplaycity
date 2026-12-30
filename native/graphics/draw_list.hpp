#pragma once

#include "frustum.hpp"
#include "objects.hpp"
#ifndef RPC_GPU
#include "program.hpp"
#endif

#include <span>
#include <string>
#include <vector>

namespace rpc {
class Geometry;

#ifdef RPC_GPU
namespace gpu {
class Recorder;
}
using SceneryMesh = gpu::MeshBuffer;
struct SceneryProgram {
    gpu::Recorder& recorder;
};
#else
using SceneryMesh = Mesh;
// The two programs for static scenery share their inputs. Shadows only need the depth.
class SceneryProgram : public Program {
  public:
    SceneryProgram(const std::string& vertex, const std::string& fragment, bool textured)
        : Program(vertex, fragment), model(uniform("model")), placement(uniform("placement[0]")),
          surface(uniform("surface")), tint(textured ? uniform("colDiffuse") : -1),
          glow(textured ? uniform("glow") : -1), body(textured ? uniform("body") : -1), textured(textured) {}

    int model, placement, surface, tint, glow, body;
    bool textured;
};

#endif

// Collect opaque scenery, skip what the camera cannot see and submit the rest front to back.
class DrawList {
  public:
    void begin(const Matrix& clip, Vector3 origin, DepthRange depth = DepthRange::standard);
    bool visible(double x, double y, double z, float radius) const;
    void add(const Geometry& geometry, Matrix model);
    // How wet and dirty the geometry from here on is and how fast it moves, see shaders/bodywork.glsl.
    void weather(Vector3 share) { weathered = share; }
    void transition(const Geometry& geometry, float x, float z, float mask);
    void add(StaticModel& model, int level, const std::vector<Placement>& objects, bool textured = true,
             std::span<const float> masks = {});
    void submit(const SceneryProgram& program);
#ifdef RPC_GPU
    // Blend the clear panes of all submitted scenery over the picture, the farthest first.
    void glaze(const SceneryProgram& program);
#endif

    // Draw one of several views of the same scenery without giving it up.
    void draw(const SceneryProgram& program, const Frustum& view) const;
    void clear();

    // Visit everything that was added as geometry since the last submit, with its place relative to the origin.
    template <class Visit> void meshes(Visit visit) const {
        for (const auto& item : items)
            if (item.mesh) visit(*item.mesh, models[item.first]);
    }

  private:
    struct Item {
        Sphere bounds;
        float distance;
        const SceneryMesh* mesh;
        const std::vector<StaticModel::Part>* parts;
        size_t first, count;
        bool fading = false;
    };

    struct Pane {
        float distance;
        const SceneryMesh* mesh;
        Matrix model;
    };

    Frustum frustum;
    Vector3 origin{}, weathered{};
    std::vector<Item> items;
    std::vector<Pane> panes;
    std::vector<Matrix> models;
    std::vector<Placement> placements;
};
} // namespace rpc
