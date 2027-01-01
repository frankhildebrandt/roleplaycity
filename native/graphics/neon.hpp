#pragma once

#include <raylib.h>
#include <raymath.h>

#include <future>
#include <vector>

namespace rpc {
// A piece of a glowing tube, letter or panel. shaders/neon.vs reads the same four vectors.
struct Neon {
    static constexpr float farthest = 8;    // metres after which the light has faded

    Vector3 center;
    float reach;       // metres after which this light is too faint to see
    Vector3 light;     // linear colour times the size of the surface
    float unused = 0;
    Vector4 sides;     // metres to the next wall against and along the local X axis, then the same for Z
    Vector2 levels;    // metres to the floor and to the ceiling
    Vector2 axis;      // level direction of the local X axis

    Neon(Vector3 center, Vector3 light, Vector4 sides, Vector2 levels, Vector2 axis = {1, 0});
    // The same light after a mesh has been placed, relative to an origin in the world.
    Neon placed(const Matrix& model) const;
};
static_assert(sizeof(Neon) == 16 * sizeof(float));

// Gather the glowing triangles of a mesh into pieces less than a metre long, so a long tube shines as a strip. Walls,
// floors and ceilings of the same mesh end their light. The search for them runs on its own thread, because it takes up
// to 15 ms in a large block of houses. Without anything that glows the result is not valid().
using NeonSearch = std::shared_future<std::vector<Neon>>;
NeonSearch neonLights(std::vector<Vector3> vertices, std::vector<Color> colors);

// The pieces of a lit sign. It hangs on a wall and faces the direction of its yaw.
std::vector<Neon> neonLetters(Vector3 center, float width, float height, float yaw, Color color, float glow);
} // namespace rpc
