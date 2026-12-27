#pragma once

#include "frustum.hpp"
#include "objects.hpp"
#include "program.hpp"

#include <string>
#include <vector>

namespace rpc {
class Geometry;

// The two programs for static scenery share their inputs. Shadows only need the depth.
class SceneryProgram : public Program {
  public:
    SceneryProgram(const std::string& vertex, const std::string& fragment, bool textured)
        : Program(vertex, fragment), model(uniform("model")), placement(uniform("placement[0]")),
          surface(uniform("surface")), tint(textured ? uniform("colDiffuse") : -1), textured(textured) {}

    int model, placement, surface, tint;
    bool textured;
};

// Collect opaque scenery, skip what the camera cannot see and submit the rest front to back.
class DrawList {
  public:
    void begin(const Matrix& clip, Vector3 origin);
    void add(const Geometry& geometry, Matrix model);
    void add(StaticModel& model, int level, const std::vector<Placement>& objects);
    void submit(const SceneryProgram& program);

    // Draw one of several views of the same scenery without giving it up.
    void draw(const SceneryProgram& program, const Frustum& view) const;
    void clear();

  private:
    struct Item {
        Sphere bounds;
        float distance;
        const Mesh* mesh;
        const std::vector<StaticModel::Part>* parts;
        size_t first, count;
    };

    Frustum frustum;
    Vector3 origin{};
    std::vector<Item> items;
    std::vector<Matrix> models;
    std::vector<Placement> placements;
};
} // namespace rpc
