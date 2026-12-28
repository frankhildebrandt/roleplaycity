#pragma once

#include "ink_canvas.hpp"
#include "ink_mesh.hpp"
#include <raymath.h>
#include <algorithm>
#include <cmath>

namespace rpc::tattoos {
// Both the coverage mask and the brush use the same half-open scanlines.
// Keep the original corner indices while sorting by screen height.
struct SkinTriangle {
    struct Vertex {
        Vector2 skin;
        int corner;
    };
    Vertex a, b, c;

    SkinTriangle(const Map& map, int id) {
        auto vertex = [&](int i) {
            const auto uv = map.points[map.faces[id].corners[i]].uv;
            return Vertex{uv * float(InkCanvas::side) - Vector2{0.5f, 0.5f}, i};
        };
        a = vertex(0);
        b = vertex(1);
        c = vertex(2);
        if (a.skin.y > b.skin.y) std::swap(a, b);
        if (b.skin.y > c.skin.y) std::swap(b, c);
        if (a.skin.y > b.skin.y) std::swap(a, b);
    }

    template <class Emit> void scan(Emit emit) const {
        constexpr int side = InkCanvas::side;
        for (int y = std::max(0, int(std::ceil(a.skin.y))); y < c.skin.y && y < side; ++y) {
            auto edge = [y](Vector2 p, Vector2 q) { return p.x + (q.x - p.x) * ((y - p.y) / (q.y - p.y)); };
            const float p = edge(a.skin, c.skin);
            const float q = y < b.skin.y ? edge(a.skin, b.skin) : edge(b.skin, c.skin);
            const int left = std::max(0, int(std::ceil(std::min(p, q))));
            const int right = std::min(side, int(std::ceil(std::max(p, q))));
            if (left < right) emit(y, left, right);
        }
    }
};

// Filtering reads through UV seams. Give each unused texel in the gutter to the nearest
// chart edge. Occupied texels are never padded, even if a different island is very close.
class Gutter {
    static constexpr int side = InkCanvas::side;
    std::vector<std::vector<int>> edges;

    static int distance(int a, int b) {
        const int x = a % side - b % side, y = a / side - b / side;
        return x * x + y * y;
    }

    explicit Gutter(const Map& map) : edges(map.faces.size()) {
        std::vector<int> owner(side * side, -1);
        for (int id = 0; id < int(map.faces.size()); ++id) {
            SkinTriangle(map, id).scan([&](int y, int left, int right) {
                std::fill(owner.begin() + y * side + left, owner.begin() + y * side + right, id);
            });
        }
        // Keep interior face IDs non-negative and encode a padding source as -2 minus its address.
        for (int y = 1; y < side - 1; ++y) {
            for (int x = 1; x < side - 1; ++x) {
                const int src = y * side + x;
                if (owner[src] < 0 || (owner[src - 1] >= 0 && owner[src + 1] >= 0 && owner[src - side] >= 0 &&
                                       owner[src + side] >= 0))
                    continue;
                for (int j = std::max(y - 2, 0); j <= std::min(y + 2, side - 1); ++j) {
                    for (int i = std::max(x - 2, 0); i <= std::min(x + 2, side - 1); ++i) {
                        const int dst = j * side + i;
                        auto& value = owner[dst];
                        if (value >= 0) continue;
                        if (value == -1 || distance(src, dst) < distance(-2 - value, dst)) value = -2 - src;
                    }
                }
            }
        }
        for (int i = 0; i < side * side; ++i)
            if (owner[i] < -1) edges[owner[-2 - owner[i]]].push_back(i);
    }

  public:
    const std::vector<int>& pixels(int id) const { return edges[id]; }

    static const Gutter& get(int body) {
        if (body == 1) {
            static const Gutter male(surface(1));
            return male;
        }
        static const Gutter female(surface(2));
        return female;
    }
};
} // namespace rpc::tattoos
