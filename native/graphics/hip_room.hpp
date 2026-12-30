#pragma once

#include "polar_grid.hpp"

namespace rpc {
// Measure a garment around the hips. Trousers record their outermost cloth. A jacket records its lining
// and hangs over them wherever the two would touch.
class HipRoom {
    static constexpr float centre = -.026f, reach = .36f;
    PolarGrid<72, 52> grid;

    static Offset local(const Offset& p) { return {p.x, p.y, p.z - centre}; }

  public:
    HipRoom(int body, const std::vector<float>& points, const std::vector<unsigned short>& indices,
            bool lining = false)
        : grid((body == 2 ? .892f : .984f) + .21f, reach) {
        auto vertex = [&](std::size_t i) {
            const float* p = &points[3 * indices[i]];
            return local({p[0], p[1], p[2]});
        };
        for (std::size_t i = 0; i + 2 < indices.size(); i += 3)
            grid.add({vertex(i), vertex(i + 1), vertex(i + 2)}, lining);
        if (lining) return;
        for (std::size_t i = 0; i < indices.size(); ++i) grid.stud(vertex(i));
    }

    // Replace the measured lining with the distance it has to move outwards. Share it with the neighbouring
    // samples, which also carry the hem, the front edges and the pockets.
    void settle(const HipRoom& under) {
        auto need = grid.radius;
        for (int j = 0; j < grid.rows; ++j) {
            for (int i = 0; i < grid.columns; ++i) {
                const float outer = under.grid.radius[j][i], inner = grid.radius[j][i];
                need[j][i] = inner && outer ? std::clamp(outer + .005f - inner, 0.f, .045f) : 0;
            }
        }
        for (int j = 0; j < grid.rows; ++j)
            for (int i = 0; i < grid.columns; ++i) {
                float& most = grid.radius[j][i] = 0;
                for (int y = std::max(0, j - 2); y <= std::min(grid.rows - 1, j + 2); ++y)
                    for (int x = i - 2; x <= i + 2; ++x) most = std::max(most, need[y][grid.wrap(x)]);
            }
        grid.blur(2);
    }

    // The greatest distance that a jacket moves towards the hanging hands.
    float side() const {
        float most = 0;
        for (const auto& row : grid.radius)
            for (int i : {-2, -1, 0, 1, 2})
                most = std::max({most, row[grid.wrap(i)], row[grid.wrap(i + grid.columns / 2)]});
        return most;
    }

    Offset at(const Offset& p) const {
        const Offset q = local(p);
        const float r = std::hypot(q.x, q.z);
        if (r < .03f) return {};
        const float blend = std::clamp(grid.row(q) / 5, 0.f, 1.f) * std::clamp((reach - r) / .04f, 0.f, 1.f);
        const float move = blend * grid.at(q) / r;
        return {q.x * move, 0, q.z * move};
    }
};
} // namespace rpc
