#pragma once

#include <raylib.h>
#include <raymath.h>

#include <bit>
#include <cmath>
#include <cstdint>
#include <numeric>
#include <span>
#include <stdexcept>
#include <unordered_map>
#include <vector>

namespace rpc::smooth {
struct Point {
    long x, y, z;
    uint32_t color;
    bool operator==(const Point&) const = default;
};

struct Hash {
    size_t operator()(const Point& p) const {
        return p.x * 73856093u ^ p.y * 19349663u ^ p.z * 83492791u ^ p.color;
    }
};

// Join corners across shared edges only. A single shared point never joins separate panels.
class Fans {
    std::vector<size_t> parent;

  public:
    explicit Fans(size_t count) : parent(count) { std::iota(parent.begin(), parent.end(), 0u); }

    size_t root(size_t i) {
        while (parent[i] != i) {
            parent[i] = parent[parent[i]];
            i = parent[i];
        }
        return i;
    }

    void join(size_t a, size_t b) { parent[root(a)] = root(b); }
};

inline size_t next(size_t i) { return i % 3 == 2 ? i - 2 : i + 1; }

// Weight by the corner angle so splitting a large panel into strips won't alter the highlight.
inline Vector3 contribution(std::span<const Vector3> positions, Vector3 normal, size_t i) {
    const auto a = positions[next(i)] - positions[i];
    const auto b = positions[next(next(i))] - positions[i];
    return normal * std::atan2(Vector3Length(Vector3CrossProduct(a, b)), Vector3DotProduct(a, b));
}

inline void apply(std::span<const Vector3> p, std::span<Vector3> normals, std::span<const Color> colors,
                  float degrees, size_t from = 0) {
    if (!(degrees >= 0 && degrees <= 90) || from > p.size() / 3 || p.size() % 3 != 0 ||
        p.size() != normals.size() || p.size() != colors.size())
        throw std::invalid_argument("Invalid smoothing angle or range");
    if (degrees == 0 || from == p.size() / 3) return;
    p = p.subspan(3 * from);
    normals = normals.subspan(3 * from);
    colors = colors.subspan(3 * from);
    const auto threshold = std::cos(degrees * DEG2RAD);
    Fans fans(p.size());
    std::unordered_map<Point, uint32_t, Hash> points(p.size());
    std::unordered_multimap<uint64_t, size_t> edges(p.size());
    std::vector<Vector3> sums(p.size());
    for (size_t t = 0; t < p.size(); t += 3) {
        // Tubes and ovals already have analytic vertex normals.
        if (Vector3LengthSqr(normals[t]) < 0.99f || !Vector3Equals(normals[t], normals[t + 1]) ||
            !Vector3Equals(normals[t], normals[t + 2])) continue;
        uint64_t id[3];
        for (size_t k = 0; k < 3; ++k) {
            const auto v = p[t + k];
            const Point key{std::lround(v.x * 100000), std::lround(v.y * 100000),
                            std::lround(v.z * 100000), std::bit_cast<uint32_t>(colors[t + k])};
            id[k] = points.try_emplace(key, static_cast<uint32_t>(points.size())).first->second;
        }
        for (size_t k = 0; k < 3; ++k) {
            const auto i = t + k;
            const auto a = id[k], b = id[(k + 1) % 3];
            if (a == b) continue;
            const auto [first, last] = edges.equal_range(b << 32 | a);
            for (auto edge = first; edge != last; ++edge) {
                const auto j = edge->second;
                if (Vector3DotProduct(normals[i], normals[j]) >= threshold) {
                    fans.join(i, next(j));
                    fans.join(next(i), j);
                }
            }
            edges.emplace(a << 32 | b, i);
        }
    }
    for (size_t i = 0; i < p.size(); ++i)
        if (fans.root(i) != i) sums[fans.root(i)] += contribution(p, normals[i], i);
    for (size_t i = 0; i < p.size(); ++i)
        if (Vector3LengthSqr(sums[i]) > 0) sums[i] = Vector3Normalize(sums[i] + contribution(p, normals[i], i));
    for (size_t i = 0; i < p.size(); ++i) {
        const auto n = sums[fans.root(i)];
        if (Vector3LengthSqr(n) > 0) normals[i] = n;
    }
}
} // namespace rpc::smooth
