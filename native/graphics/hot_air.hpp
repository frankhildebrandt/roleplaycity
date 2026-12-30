#pragma once

#include "post_camera.hpp"

#include <algorithm>
#include <array>
#include <vector>

namespace rpc {
// Air that rises from an exhaust or a chimney and bends the picture behind it.
struct HotAir {
    Vector3 position, way; // where it starts and how far it leads, in metres
    float width;           // of the opening
    float power;           // one bends the most
};

// The columns in view as two vectors each for shaders/post_heat.glsl: start and end in the picture, then half the width
// as a share of the picture height, a spare number, the distance and the power.
struct HotAirView {
    static constexpr int limit = 8;
    std::array<Vector4, 2 * limit> columns{};
    int count = 0;

    void add(const HotAir& air, Vector3 eye, const PostCamera& camera) {
        const auto start = Vector3Transform(air.position - eye, camera.rotation);
        const auto end = Vector3Transform(air.position + air.way - eye, camera.rotation);
        const float depth = std::min(-start.z, -end.z);
        if (count == limit || depth < 0.5f) return;
        const auto a = place(start, camera.projection), b = place(end, camera.projection);
        columns[2 * count] = {a.x, a.y, b.x, b.y};
        columns[2 * count + 1] = {0.25f * air.width * camera.projection.m5 / -start.z, 0, depth, air.power};
        ++count;
    }

  private:
    static Vector2 place(Vector3 point, const Matrix& lens) {
        return {0.5f + 0.5f * (lens.m0 * point.x / -point.z - lens.m8), 0.5f + 0.5f * (lens.m5 * point.y / -point.z - lens.m9)};
    }
};
} // namespace rpc
