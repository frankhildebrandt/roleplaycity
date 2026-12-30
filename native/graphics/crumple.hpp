#pragma once

#include <raylib.h>
#include <raymath.h>

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <tuple>
#include <utility>

namespace rpc::crumple {
constexpr float fold = 0.18f; // metres, the longest edge a crushed panel keeps

// A dent pushes everything inside an ellipsoid along one way, most of all in its middle.
struct Dent {
    Vector3 center, radius, push;

    Vector3 inside(Vector3 p) const { return (p - center) / radius; }

    float weight(Vector3 p) const {
        const float left = 1 - Vector3LengthSqr(inside(p));
        return left > 0 ? left * std::sqrt(left) : 0;
    }

    // Both triangles at an edge have to answer alike, so the order of its ends must not matter.
    bool splits(Vector3 a, Vector3 b) const {
        if (Vector3DistanceSqr(a, b) <= fold * fold) return false;
        if (std::tie(b.x, b.y, b.z) < std::tie(a.x, a.y, a.z)) std::swap(a, b);
        const auto from = inside(a), way = inside(b) - from;
        const float t = std::clamp(-Vector3DotProduct(from, way) / Vector3LengthSqr(way), 0.0f, 1.0f);
        return Vector3LengthSqr(from + way * t) < 1;
    }
};

inline float corner(int x, int y, int z, uint32_t salt) {
    uint32_t h = salt;
    for (int v : {x, y, z}) h = (h ^ static_cast<uint32_t>(v)) * 0x9e3779b1u, h ^= h >> 15;
    return static_cast<float>(h & 0xffff) / 32767.5f - 1;
}

// Waves between -1 and 1 that depend on the place alone, so panels lying on each other fold together.
inline float noise(Vector3 p, uint32_t salt) {
    constexpr float size = 0.21f;
    const Vector3 q = p / size, low{std::floor(q.x), std::floor(q.y), std::floor(q.z)};
    const auto ease = [](float t) { return t * t * (3 - 2 * t); };
    const float share[3]{ease(q.x - low.x), ease(q.y - low.y), ease(q.z - low.z)};
    float sum = 0;
    for (int i = 0; i < 8; ++i) {
        const int dx = i & 1, dy = i >> 1 & 1, dz = i >> 2;
        const float weight = (dx ? share[0] : 1 - share[0]) * (dy ? share[1] : 1 - share[1]) * (dz ? share[2] : 1 - share[2]);
        sum += weight * corner(static_cast<int>(low.x) + dx, static_cast<int>(low.y) + dy, static_cast<int>(low.z) + dz, salt);
    }
    return sum;
}

// Bent sheet metal breaks into folds instead of giving way evenly.
inline Vector3 bend(const Dent& dent, Vector3 p) {
    const float weight = dent.weight(p);
    if (weight == 0) return p;
    const float depth = Vector3Length(dent.push);
    const Vector3 crease{noise(p, 1), noise(p, 2), noise(p, 3)};
    return p + dent.push * (weight * (1 + 0.6f * noise(p, 4))) + crease * (0.22f * depth * std::sqrt(weight));
}

// The longest edge of a triangle that is still too stiff to fold, as the number of its first corner, or 3.
inline int stiff(const Dent& dent, const Vector3* corner) {
    int found = 3;
    float best = 0;
    for (int k = 0; k < 3; ++k) {
        const auto a = corner[k], b = corner[(k + 1) % 3];
        if (const float length = Vector3DistanceSqr(a, b); length > best && dent.splits(a, b)) {
            best = length;
            found = k;
        }
    }
    return found;
}
} // namespace rpc::crumple
