#pragma once

#include "polar_grid.hpp"

namespace rpc {
// Measure a garment around the hips. Trousers record their outermost cloth. A jacket records its lining
// and hangs over them wherever the two would touch. A skirt swings below the hip and needs more room there.
class HipRoom {
    static constexpr float centre = -.026f, widest = .52f;
    PolarGrid<72, 60> grid;
    // Metres of extra room per metre below the hip.
    float sway{};

    // The arms pass beside the waist, so only a skirt further down may stand off this far.
    static float reach(float down) { return std::clamp(.30f + 1.2f * (down - .21f), .30f, widest); }
    bool near(const Offset& p) const { return std::hypot(p.x, p.z) < reach(.01f * grid.row(p)); }

    static Offset local(const Offset& p) { return {p.x, p.y, p.z - centre}; }

  public:
    HipRoom(int body, const std::vector<float>& points, const std::vector<unsigned short>& indices,
            bool lining = false, bool skirt = false)
        : grid((body == 2 ? .892f : .984f) + .21f, widest), sway(skirt ? .16f : 0) {
        auto vertex = [&](std::size_t i) {
            const float* p = &points[3 * indices[i]];
            return local({p[0], p[1], p[2]});
        };
        for (std::size_t i = 0; i + 2 < indices.size(); i += 3) {
            const std::array face{vertex(i), vertex(i + 1), vertex(i + 2)};
            if (!std::all_of(face.begin(), face.end(), [&](const Offset& p) { return near(p); })) continue;
            grid.add(face, lining);
            if (lining) continue;
            for (const auto& p : face) grid.stud(p);
        }
    }

    // Replace the measured lining with the distance it has to move outwards. Share it with the neighbouring
    // samples, which also carry the hem, the front edges and the pockets.
    void settle(const HipRoom& under) {
        auto need = grid.radius;
        for (int j = 0; j < grid.rows; ++j) {
            const float clearance = .005f + under.sway * std::max(0.f, .01f * j - .21f);
            for (int i = 0; i < grid.columns; ++i) {
                const float outer = under.grid.radius[j][i], inner = grid.radius[j][i];
                need[j][i] = inner && outer ? std::clamp(outer + clearance - inner, 0.f, .30f) : 0;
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
        const float blend = std::clamp(grid.row(q) / 5, 0.f, 1.f) * std::clamp((reach(.01f * grid.row(q)) - r) / .04f, 0.f, 1.f);
        const float move = blend * grid.at(q) / r;
        return {q.x * move, 0, q.z * move};
    }
};
} // namespace rpc
