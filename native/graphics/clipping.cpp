#include "clipping.hpp"

#include <raymath.h>

#include <algorithm>
#include <cmath>
#include <utility>

namespace {
using rpc::Crossing;
using rpc::WornLayer;

// The picture covers a standing figure with outstretched arms. All lengths are in metres.
constexpr float cell = 0.002f, ground = -0.3f;
constexpr int columns = 1000, rows = 1200;
// Closer layers share a seam. Farther ones only pass behind each other, like a collar behind the neck.
constexpr float least = 0.0015f, most = 0.012f;
// Real crossings start with both layers at the same depth, so their rim stays below this gap.
constexpr float touching = 0.0025f;
// Surfaces seen nearly edge-on make every hem look like a crossing.
constexpr float steepest = 0.35f;
// A spot has to hold a square of this many pixels around one of them. Slivers along a neckline do not.
constexpr int reach = 2;

struct Hit {
    float depth, facing;
    int bone;
    bool loose;
};

struct Front : Hit {
    int layer = -1;
};

struct Cover {
    float gap{};
    int layer = -1;
};

class Picture {
  public:
    Picture(const std::vector<WornLayer>& layers, const std::vector<int>& parents, Vector3 view)
        : layers(layers), parents(parents), view(Vector3Normalize(view)),
          right(Vector3Normalize(Vector3CrossProduct(this->view, {0, 1, 0}))),
          up(Vector3CrossProduct(right, this->view)), front(columns * rows), cover(columns * rows) {
        for (int i = 0; i < static_cast<int>(layers.size()); ++i)
            draw(layers[i], [&](int at, const Hit& hit) {
                if (front[at].layer < 0 || hit.depth < front[at].depth) front[at] = {hit, i};
            });
        for (int i = 0; i < static_cast<int>(layers.size()); ++i)
            draw(layers[i], [&](int at, const Hit& hit) {
                const float gap = hit.depth - front[at].depth;
                if (covers(i, hit, front[at]) && (cover[at].layer < 0 || gap < cover[at].gap)) cover[at] = {gap, i};
            });
    }

    // Join neighbouring pixels of the same two layers into spots.
    std::vector<Crossing> spots() {
        std::vector<unsigned char> seen(cover.size());
        std::vector<Crossing> result;
        for (int at = 0; at < columns * rows; ++at)
            if (cover[at].layer >= 0 && !seen[at]) collect(at, seen, result);
        return result;
    }

  private:
    const std::vector<WornLayer>& layers;
    const std::vector<int>& parents;
    Vector3 view, right, up;
    std::vector<Front> front;
    std::vector<Cover> cover;

    Vector3 project(Vector3 p) const {
        return {Vector3DotProduct(p, right) / cell + columns / 2, (Vector3DotProduct(p, up) - ground) / cell,
                Vector3DotProduct(p, view)};
    }

    // Visit every pixel of a layer from both sides. The facing is positive on the outer side.
    template <class Visit> void draw(const WornLayer& layer, Visit&& visit) const {
        std::vector<Vector3> flat(layer.points.size());
        std::transform(layer.points.begin(), layer.points.end(), flat.begin(), [&](Vector3 p) { return project(p); });
        for (std::size_t i = 0; i + 2 < layer.indices.size(); i += 3) {
            const int ia = layer.indices[i], ib = layer.indices[i + 1], ic = layer.indices[i + 2];
            const auto a = flat[ia], b = flat[ib], c = flat[ic];
            const float area = (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x);
            if (std::abs(area) < 1e-6f) continue;
            const auto normal = Vector3Normalize(Vector3CrossProduct(layer.points[ib] - layer.points[ia],
                                                                     layer.points[ic] - layer.points[ia]));
            Hit hit{0, -Vector3DotProduct(normal, view), layer.bones[ia],
                    layer.loose[ia] || layer.loose[ib] || layer.loose[ic]};
            const auto [left, end] = std::minmax({a.x, b.x, c.x});
            const auto [low, top] = std::minmax({a.y, b.y, c.y});
            for (int y = std::max(0, int(std::ceil(low))); y <= std::min(rows - 1, int(top)); ++y)
                for (int x = std::max(0, int(std::ceil(left))); x <= std::min(columns - 1, int(end)); ++x) {
                    const float u = ((b.x - x) * (c.y - y) - (b.y - y) * (c.x - x)) / area;
                    const float v = ((c.x - x) * (a.y - y) - (c.y - y) * (a.x - x)) / area;
                    if (u < 0 || v < 0 || u + v > 1) continue;
                    hit.depth = u * a.z + v * b.z + (1 - u - v) * c.z;
                    visit(y * columns + x, hit);
                }
        }
    }

    bool neighbours(int a, int b) const { return a == b || parents[a] == b || parents[b] == a; }

    bool covers(int layer, const Hit& hit, const Front& seen) const {
        const float gap = hit.depth - seen.depth;
        return layers[layer].rank > layers[seen.layer].rank && gap >= least && gap <= most && !hit.loose &&
               !seen.loose && hit.facing >= steepest && seen.facing >= steepest && neighbours(hit.bone, seen.bone);
    }

    bool same(int a, int b) const { return cover[a].layer == cover[b].layer && front[a].layer == front[b].layer; }

    bool wide(int at) const {
        const int x = at % columns, y = at / columns;
        if (x < reach || y < reach || x >= columns - reach || y >= rows - reach) return false;
        for (int v = -reach; v <= reach; ++v)
            for (int u = -reach; u <= reach; ++u)
                if (!same(at, at + v * columns + u)) return false;
        return true;
    }

    void collect(int start, std::vector<unsigned char>& seen, std::vector<Crossing>& result) const {
        std::vector<int> spot{start};
        seen[start] = 1;
        for (std::size_t i = 0; i < spot.size(); ++i) {
            const int at = spot[i], x = at % columns;
            for (const auto& [next, inside] : {std::pair{at - 1, x > 0}, std::pair{at + 1, x < columns - 1},
                                               std::pair{at - columns, at >= columns},
                                               std::pair{at + columns, at < columns * (rows - 1)}}) {
                if (!inside || seen[next] || !same(at, next)) continue;
                seen[next] = 1;
                spot.push_back(next);
            }
        }
        const auto [near, far] = std::minmax_element(spot.begin(), spot.end(),
                                                     [&](int a, int b) { return cover[a].gap < cover[b].gap; });
        if (cover[*near].gap > touching || std::none_of(spot.begin(), spot.end(), [&](int at) { return wide(at); }))
            return;
        Vector3 sum{};
        for (const int at : spot)
            sum += Vector3{float(at % columns), float(at / columns), front[at].depth};
        const auto middle = sum / static_cast<float>(spot.size());
        result.push_back({front[start].layer, cover[start].layer, spot.size() * cell * cell * 1e4f,
                          cover[*far].gap * 1000,
                          right * ((middle.x - columns / 2) * cell) + up * (middle.y * cell + ground) + view * middle.z});
    }
};
} // namespace

std::vector<Crossing> rpc::findCrossings(const std::vector<WornLayer>& layers, const std::vector<int>& parents,
                                         Vector3 view) {
    return Picture(layers, parents, view).spots();
}
