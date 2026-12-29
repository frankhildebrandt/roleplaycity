#pragma once

#include <raylib.h>

#include <array>
#include <unordered_map>
#include <vector>

#include "gpu/mesh.hpp"
#include "graphics/rig.hpp"

namespace rpc::gpu {
// The face and the joints of one figure, just as person.vs reads them.
struct Palette {
    Vector4 blend;
    std::array<float16, jointLimit> bones;
};

// Remembers where moving things stood in the last frame. A Lua script only ever draws the current one.
class Trails {
  public:
    struct Figure {
        Palette palette;
        Matrix model;
    };

    // Call once per frame, before the first thing is drawn. Positions are relative to the origin.
    void advance(Vector3 origin);
    // Return the last placement of this mesh, or the current one when nothing similar stood nearby.
    Matrix follow(const MeshBuffer& mesh, const Matrix& model);
    // Return the figure of the last frame, or the current one when it was not in view.
    const Figure& follow(const Pose& pose, const Palette& palette, const Matrix& model);

  private:
    template <class T> struct Steps {
        std::vector<T> now, before;
    };
    Matrix moved(Matrix model) const;

    std::unordered_map<const MeshBuffer*, Steps<Matrix>> meshes;
    std::unordered_map<const Pose*, Steps<Figure>> figures;
    Vector3 origin{}, shift{};
};
} // namespace rpc::gpu
