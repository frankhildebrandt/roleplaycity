#pragma once

#include <raylib.h>
#include <raymath.h>
#include <vector>

namespace rpc {
// A painted window with a light behind it, or a clear pane that lets daylight in. shaders/windows.vs reads the same three
// vectors.
struct LitWindow {
    Vector3 center;
    float room;        // number of the room as in shaders/world.vs, complete once the mesh has been placed
    Vector2 facing;    // level direction out of the wall, either one for a clear pane
    Vector2 size;      // in metres
    Vector4 tint;      // holds the kind of room, see roomStyle() in shaders/room_sets.glsl, or the tag of clear glass

    bool clear() const;
    // The same window after a mesh has been placed, relative to an origin in the world.
    LitWindow placed(const Matrix& model, Vector3 origin) const;
};
static_assert(sizeof(LitWindow) == 12 * sizeof(float));

// Find the lit windows and the clear panes of a mesh. Each one consists of two triangles in a row. The two faces of a
// thin box count once.
std::vector<LitWindow> litWindows(const std::vector<Vector3>& vertices, const std::vector<Vector3>& normals,
                                  const std::vector<Color>& colors);
} // namespace rpc
