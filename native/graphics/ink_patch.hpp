#pragma once

#include "ink_mesh.hpp"
#include <raymath.h>
#include <algorithm>
#include <cmath>

namespace rpc::tattoos {
// A local tangent frame carried along the skin, in metres from the chosen anchor.
struct Frame {
    Vector3 position, normal, right;
    Vector2 flat{};

    Frame follow(const Point& to) const {
        const auto bend = normal + to.normal;
        const auto mid = Vector3Normalize(bend);
        auto edge = to.position - position;
        edge -= (mid + normal) * (Vector3DotProduct(edge, normal) / (1 + Vector3DotProduct(normal, mid)));
        const auto t = right - bend * (Vector3DotProduct(right, to.normal) /
                                        std::max(0.001f, 1 + Vector3DotProduct(normal, to.normal)));
        const Vector2 offset{Vector3DotProduct(edge, right),
                             Vector3DotProduct(edge, Vector3CrossProduct(right, normal))};
        return {to.position, to.normal, Vector3Normalize(t), flat + offset};
    }
};

// Visit only the connected patch within reach of the design. Walking along welded mesh edges
// keeps opposite sides of a fold apart even when their positions are only millimetres apart.
class Patch {
    struct Node {
        Frame frame;
        float distance;
        unsigned stamp;
    };
    struct Step {
        float distance;
        int corner;
        bool operator<(const Step& b) const { return distance > b.distance; }
    };
    std::vector<Node> nodes;
    std::vector<Step> heap;
    std::vector<int> faces;
    std::vector<unsigned> seen;
    unsigned stamp = 0;

    void visit(const Map& map, const Frame& frame, float distance, int corner) {
        const auto& point = map.points[corner];
        auto& next = nodes[point.weld];
        if (next.stamp == stamp && next.distance <= distance) return;
        distance += Vector3Distance(frame.position, point.position);
        if (next.stamp == stamp && next.distance <= distance) return;
        next = {frame.follow(point), distance, stamp};
        heap.push_back({distance, corner});
        std::push_heap(heap.begin(), heap.end());
    }

  public:
    const std::vector<int>& unfold(const Map& map, int first, const Frame& start, float size) {
        nodes.resize(map.adjacent.size());
        seen.resize(map.faces.size());
        if (++stamp == 0) {
            std::fill(seen.begin(), seen.end(), 0);
            for (auto& node : nodes) node.stamp = 0;
            ++stamp;
        }
        heap.clear();
        faces.clear();
        faces.push_back(first);
        seen[first] = stamp;
        for (int corner : map.faces[first].corners) visit(map, start, 0, corner);
        // Allow for paths following triangle edges instead of crossing the interior.
        // Small motifs still need to reach a neighbour across the middle of a long edge.
        const float reach = size * 0.90f + 0.022f;
        while (!heap.empty() && heap.front().distance <= reach) {
            std::pop_heap(heap.begin(), heap.end());
            const auto [distance, corner] = heap.back();
            heap.pop_back();
            const auto weld = map.points[corner].weld;
            const auto& here = nodes[weld];
            if (here.distance < distance) continue;
            for (int id : map.adjacent[weld]) {
                if (seen[id] != stamp) {
                    seen[id] = stamp;
                    faces.push_back(id);
                }
                for (int next : map.faces[id].corners) visit(map, here.frame, distance, next);
            }
        }
        return faces;
    }

    // Where two directions meet behind a limb, continue the nearer side across one triangle.
    // Interpolating directly between the two would repeat the entire motif at that seam.
    std::array<Vector2, 3> coordinates(const Map& map, const Face& face) const {
        auto node = [&](int i) -> const Node& { return nodes[map.points[i].weld]; };
        const auto& ids = face.corners;
        const auto closest = *std::min_element(ids.begin(), ids.end(), [&](int a, int b) {
            return node(a).distance < node(b).distance;
        });
        const auto& root = node(closest).frame;
        std::array<Vector2, 3> uv{};
        for (size_t i = 0; i < ids.size(); ++i) {
            const auto& point = map.points[ids[i]];
            const auto delta = node(ids[i]).frame.flat - root.flat;
            const float edge = Vector3DistanceSqr(point.position, root.position);
            uv[i] = Vector2LengthSqr(delta) > 2.56f * edge ? root.follow(point).flat : node(ids[i]).frame.flat;
        }
        return uv;
    }
};
} // namespace rpc::tattoos
