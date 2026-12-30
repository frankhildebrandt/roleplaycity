#include "body_lod.hpp"
#include <raymath.h>
#include <algorithm>
#include <numeric>

namespace {
using Index = unsigned short;
struct Edge {
    Index a, b;
};
using Ring = std::vector<Edge>;
Vector3 point(std::span<const float> values, Index i) {
    return {values[3 * i], values[3 * i + 1], values[3 * i + 2]};
}

// A closed fan has one incoming and one outgoing edge at every neighbour.
// Open borders (including UV seams and clothing contacts) keep their original indices.
bool closed(const Ring& ring) {
    if (ring.size() < 4 || ring.size() > 20) return false;
    for (auto [a, b] : ring) {
        int in = 0, out = 0;
        for (auto e : ring) {
            in += e.b == a;
            out += e.a == a;
        }
        if (in != 1 || out != 1) return false;
    }
    return true;
}

bool safe(std::span<const float> xyz, const std::vector<Ring>& rings, Index from, Index to) {
    int shared = 0;
    for (auto [a, b] : rings[from]) {
        if (std::any_of(rings[to].begin(), rings[to].end(), [&](Edge e) { return e.a == a; })) ++shared;
        if (a == to || b == to) continue;
        auto edge = Vector3Subtract(point(xyz, b), point(xyz, a));
        auto normal = [&](Index i) {
            return Vector3CrossProduct(edge, Vector3Subtract(point(xyz, i), point(xyz, a)));
        };
        auto n = normal(from), m = normal(to);
        float dot = Vector3DotProduct(n, m);
        if (dot <= 0 || dot * dot < 0.8f * Vector3LengthSqr(n) * Vector3LengthSqr(m)) return false;
    }
    return shared == 2;
}
} // namespace

// Collapse independent short edges on the neutral rig. No vertex attributes are interpolated.
std::vector<unsigned short> rpc::bodyLod(std::span<const float> xyz, std::span<const float> normals,
                                         std::span<const Index> indices, std::span<const unsigned> groups) {
    std::vector<Index> result(indices.begin(), indices.end());
    std::vector<Ring> rings(xyz.size() / 3);
    std::vector<Index> remap(rings.size());
    for (int pass = 0; pass < 5; ++pass) {
        for (auto& ring : rings)
            ring.clear();
        for (size_t i = 0; i < result.size(); i += 3) {
            auto a = result[i], b = result[i + 1], c = result[i + 2];
            rings[a].push_back({b, c});
            rings[b].push_back({c, a});
            rings[c].push_back({a, b});
        }
        std::iota(remap.begin(), remap.end(), 0);
        std::vector<bool> locked(rings.size());
        for (Index i = 0; i < rings.size(); ++i) {
            locked[i] = !closed(rings[i]);
            if (!groups.empty())
                for (auto e : rings[i])
                    if (groups[i] != groups[e.a]) locked[i] = true;
        }
        for (Index i = 0; i < rings.size(); ++i) {
            if (locked[i]) continue;
            float best = groups.empty() ? 0.009f * 0.009f : 0.026f * 0.026f;
            for (auto [a, b] : rings[i]) {
                if (locked[a]) continue;
                if (!groups.empty()) {
                    auto edge = Vector3Subtract(point(xyz, i), point(xyz, a));
                    if (std::abs(Vector3DotProduct(edge, point(normals, i))) > 0.0015f ||
                        std::abs(Vector3DotProduct(edge, point(normals, a))) > 0.0015f)
                        continue;
                }
                auto d = Vector3DistanceSqr(point(xyz, i), point(xyz, a));
                if (d < best && Vector3DotProduct(point(normals, i), point(normals, a)) > 0.94f &&
                    safe(xyz, rings, i, a)) {
                    best = d;
                    remap[i] = a;
                }
            }
            if (remap[i] != i) {
                locked[i] = true;
                for (auto e : rings[i])
                    locked[e.a] = true;
                for (auto e : rings[remap[i]])
                    locked[e.a] = true;
            }
        }
        size_t write = 0;
        for (size_t i = 0; i < result.size(); i += 3) {
            auto a = remap[result[i]], b = remap[result[i + 1]], c = remap[result[i + 2]];
            if (a == b || b == c || c == a) continue;
            result[write++] = a;
            result[write++] = b;
            result[write++] = c;
        }
        if (write == result.size()) break;
        result.resize(write);
    }
    return result;
}
