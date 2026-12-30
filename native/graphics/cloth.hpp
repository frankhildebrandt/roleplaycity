#pragma once

#include <raylib.h>

#include <algorithm>
#include <cmath>

namespace rpc {
// Cloth that is held along one edge. Every vertex carries its free length up to that edge and the heading of the cloth,
// packed the way shaders/cloth.glsl reads them. Zero length stays where it is.
struct Cloth {
    enum Kind { none, flag, hem, sheet };

    // Heading is the direction along the cloth, counted from X to Z.
    static Vector2 mark(Kind kind, float loose, float heading) {
        const float turn = 2 * PI, around = heading - turn * std::floor(heading / turn);
        return {std::max(loose, 0.0f), -(8.0f * static_cast<float>(kind) + around)};
    }

    // Imported models face Z. A flag leaves its pole along X, a hem and a sheet hang below their edge. Whatever lies
    // lower or farther back belongs to a post or a frame and stays as it is.
    Kind kind = none;
    float edge = 0, low = -INFINITY, back = -INFINITY;

    bool holds(Vector3 point) const {
        if (kind == none || point.y < low || point.z < back) return false;
        return kind == flag ? point.x > edge : point.y < edge;
    }
    Vector2 mark(Vector3 point) const {
        if (!holds(point)) return {};
        return mark(kind, kind == flag ? point.x - edge : edge - point.y, 0);
    }
};
} // namespace rpc
