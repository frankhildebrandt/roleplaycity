#pragma once

#include <raylib.h>
#include <raymath.h>

#include <algorithm>
#include <array>
#include <cmath>
#include <cstddef>
#include <vector>

namespace rpc::cut {
constexpr int none = -1;
constexpr float grain = 1e-5f; // metres, how far a corner may lie outside without being cut off

struct Corner {
    Vector3 point, normal;
    Color color;
    Vector2 uv, secondary;
};

// A flat piece of the body. Each edge remembers the side of the outline that it was cut along.
struct Piece {
    std::vector<Corner> corners;
    std::vector<int> seams;
};

// One side of a part, seen along the X axis. The seam gets a rim, so the sheet metal does not look like paper.
struct Edge {
    float z, y;
    bool rim;
};

inline Corner between(const Corner& a, const Corner& b, float t) {
    return {Vector3Lerp(a.point, b.point, t), Vector3Normalize(Vector3Lerp(a.normal, b.normal, t)), a.color,
            Vector2Lerp(a.uv, b.uv, t), Vector2Lerp(a.secondary, b.secondary, t)};
}

// A part reaches through the skin on one side of the car, down to a plane that may lean inwards from its lowest to its
// highest corner. The outline is convex.
class Shape {
  public:
    Shape(float side, float low, float high, std::vector<Edge> outline) : side(side), outline(std::move(outline)) {
        float bottom = this->outline.front().y, top = bottom;
        for (const auto& corner : this->outline) {
            bottom = std::min(bottom, corner.y);
            top = std::max(top, corner.y);
            middle = Vector2Add(middle, {corner.z, corner.y});
        }
        middle = Vector2Scale(middle, 1.0f / static_cast<float>(this->outline.size()));
        for (std::size_t i = 0; i < this->outline.size(); ++i) lines.push_back(line(i));
        lean = (high - low) / (top - bottom);
        foot = low - lean * bottom;
    }

    std::size_t sides() const { return outline.size(); }
    bool rimmed(int seam) const { return seam != none && outline[seam].rim; }
    float inner(float y) const { return foot + lean * y; }

    // Metres inside one side of the outline, or outside the inner plane for the number after the last side.
    float depth(std::size_t i, Vector3 p) const {
        if (i == outline.size()) return p.x * side - inner(p.y);
        return lines[i].x * p.z + lines[i].y * p.y + lines[i].z;
    }

    // Whether a triangle lies completely outside one side. Most of a body does, far away from the part.
    bool misses(const Vector3* corners) const {
        for (std::size_t i = 0; i <= outline.size(); ++i)
            if (depth(i, corners[0]) < -grain && depth(i, corners[1]) < -grain && depth(i, corners[2]) < -grain) return true;
        return false;
    }

    // Where a point of the skin lies on the inner plane.
    Vector3 behind(Vector3 p) const { return {side * inner(p.y), p.y, p.z}; }

    float side;

  private:
    // The distance from one side as factors of z, y and 1, positive towards the middle.
    Vector3 line(std::size_t i) const {
        const auto &a = outline[i], &b = outline[(i + 1) % outline.size()];
        const Vector2 along = Vector2Normalize({b.z - a.z, b.y - a.y});
        const Vector3 result{-along.y, along.x, along.y * a.z - along.x * a.y};
        return result.x * middle.x + result.y * middle.y + result.z > 0 ? result : Vector3Negate(result);
    }

    std::vector<Edge> outline;
    std::vector<Vector3> lines;
    Vector2 middle{};
    float lean, foot;
};

// Keep the inside of a piece and hand back what lies outside of this side.
inline Piece split(Piece& piece, const Shape& shape, std::size_t side) {
    const int seam = side < shape.sides() ? static_cast<int>(side) : none;
    Piece kept, rest;
    const auto count = piece.corners.size();
    const auto add = [](Piece& to, const Corner& corner, int tag) {
        to.corners.push_back(corner);
        to.seams.push_back(tag);
    };
    for (std::size_t i = 0; i < count; ++i) {
        const auto &a = piece.corners[i], &b = piece.corners[(i + 1) % count];
        const float from = shape.depth(side, a.point), to = shape.depth(side, b.point);
        const bool in = from >= -grain, next = to >= -grain;
        add(in ? kept : rest, a, piece.seams[i]);
        if (in == next) continue;
        const auto edge = between(a, b, std::clamp(from / (from - to), 0.0f, 1.0f));
        add(in ? kept : rest, edge, seam);
        add(in ? rest : kept, edge, piece.seams[i]);
    }
    piece = std::move(kept);
    return rest;
}
} // namespace rpc::cut
