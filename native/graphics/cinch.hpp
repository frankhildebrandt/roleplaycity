#pragma once

#include "polar_grid.hpp"
#include "shirt_fit.hpp"

namespace rpc {
// Gathers loose cloth below corsets and level belts. The harness is measured around the trunk on the bare
// figure. Beside the leather the cloth swells again at an angle of 45 degrees.
class Cinch {
    static constexpr float centre = -.035f, ease = .003f, rest = .2f, open = 1;
    using Grid = PolarGrid<72, 48>;
    Grid limit;

    static Offset local(const Offset& p) { return {p.x, p.y, p.z - centre}; }

    // Only leather that runs around most of the body can hold cloth in. Single straps lie on top of it.
    // Cloth spans the openings of a lattice in a straight line.
    static std::array<float, Grid::columns> girdle(const Grid::Grid& leather, int row) {
        std::array<float, Grid::columns> around{};
        std::vector<int> covered;
        for (int i = 0; i < Grid::columns; ++i) {
            for (int j = std::max(0, row - 1); j <= std::min(Grid::rows - 1, row + 1); ++j)
                around[i] = std::max(around[i], leather[j][i]);
            if (around[i] > 0) covered.push_back(i);
        }
        if (covered.size() <= Grid::columns * 7 / 10) return {};
        for (std::size_t n = 0; n < covered.size(); ++n) {
            const int from = covered[n], next = covered[(n + 1) % covered.size()];
            const int gap = Grid::wrap(next - from);
            for (int k = 1; k < gap; ++k)
                around[Grid::wrap(from + k)] = std::lerp(around[from], around[next], float(k) / gap);
        }
        return around;
    }

    void swell() {
        for (int step = 0; step < 12; ++step) {
            const auto before = limit.radius;
            for (int j = 0; j < Grid::rows; ++j)
                for (int i = 0; i < Grid::columns; ++i) {
                    float& value = limit.radius[j][i];
                    if (j > 0) value = std::min(value, before[j - 1][i] + .01f);
                    if (j + 1 < Grid::rows) value = std::min(value, before[j + 1][i] + .01f);
                    for (int side : {i - 1, i + 1}) value = std::min(value, before[j][Grid::wrap(side)] + .013f);
                }
        }
    }

  public:
    Cinch(int body, const std::vector<float>& points, const std::vector<unsigned short>& indices)
        : limit((body == 2 ? shirt::female : shirt::male).shoulder.y - .10f, .42f) {
        for (std::size_t i = 0; i + 2 < indices.size(); i += 3) {
            std::array<Offset, 3> face;
            for (int k = 0; k < 3; ++k) {
                const float* p = &points[3 * indices[i + k]];
                face[k] = local({p[0], p[1], p[2]});
            }
            limit.add(face, false);
        }
        const auto leather = limit.radius;
        for (int j = 0; j < Grid::rows; ++j) {
            const auto around = girdle(leather, j);
            for (int i = 0; i < Grid::columns; ++i) limit.radius[j][i] = around[i] > 0 ? around[i] + ease : open;
        }
        swell();
    }

    // Keep a fifth of the spare width, so that several layers stay in order.
    Offset at(const Offset& p) const {
        const Offset q = local(p);
        const float r = std::hypot(q.x, q.z), room = limit.at(q);
        if (r < .03f || !room || r <= room) return {};
        const float move = (1 - rest) * (room - r) / r;
        return {q.x * move, 0, q.z * move};
    }
};
} // namespace rpc
