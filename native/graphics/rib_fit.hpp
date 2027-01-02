#pragma once

#include "polar_grid.hpp"

namespace rpc {
// The front panel cannot see the sides of the cups or the band across the shoulder blades.
// Measure both layers around the ribs, keeping the inside of the shirt and outside of the bra.
class RibFit {
    using Grid = PolarGrid<96, 36>;
    Grid samples;
    std::array<float, 41> straps{};

    static float column(float x) { return std::clamp(x * 100 + 20, 0.f, 39.99f); }

    static Offset local(Offset p) { return {p.x, p.y, p.z + .025f}; }

  public:
    RibFit(float shoulder, const std::vector<float>& points, const std::vector<unsigned short>& indices, bool outer)
        : samples(shoulder + .04f, .26f) {
        for (size_t i = 0; i + 2 < indices.size(); i += 3) {
            std::array<Offset, 3> face;
            for (int k = 0; k < 3; ++k) {
                const float* p = &points[3 * indices[i + k]];
                face[k] = local({p[0], p[1], p[2]});
            }
            samples.add(face, outer);
            if (!outer) {
                for (auto p : face)
                    if (p.y > shoulder - .03f && std::abs(p.x) < .16f)
                        straps[std::lround(column(p.x))] = 1;
            }
        }
    }

    // Keep the bra fixed. Thin fabric can settle into shallow valleys between its raised seams.
    void cover(const RibFit& bra, float softness) {
        // The radial grid cannot lift the horizontal cloth over a shoulder strap.
        for (size_t i = 1; i + 1 < straps.size(); ++i)
            straps[i] = (bra.straps[i - 1] + 2 * bra.straps[i] + bra.straps[i + 1]) * .25f;
        auto& move = samples.radius;
        const float gap = std::lerp(.006f, .0035f, softness);
        for (int j = 0; j < Grid::rows; ++j) {
            for (int i = 0; i < Grid::columns; ++i) {
                const float outer = move[j][i], inner = bra.samples.radius[j][i];
                const float slack = outer - inner;
                move[j][i] = outer && inner && slack < .026f
                    ? std::clamp(gap - slack, 0.f, .025f) : 0.f;
            }
        }
        const auto contact = move;
        samples.blur(softness < .5f ? 5 : 2);
        for (int j = 1; j < Grid::rows - 1; ++j)
            for (int i = 0; i < Grid::columns; ++i)
                for (int k = -1; k <= 1; ++k) {
                    const int col = Grid::wrap(i + k);
                    for (int h = -1; h <= 1; ++h) {
                        const float falloff = .002f * (std::abs(k) + std::abs(h));
                        move[j][i] = std::max(move[j][i], contact[j + h][col] - falloff);
                    }
                }
        samples.blur(1);
    }

    Offset at(Offset p) const {
        const auto q = local(p);
        const float radius = std::max(.03f, std::hypot(q.x, q.z));
        const float trunk = std::clamp((.195f - std::abs(q.x)) / .035f, 0.f, 1.f);
        const float push = trunk * samples.at(q) / radius;
        const float x = column(q.x);
        const int i = int(x);
        const float strap = std::lerp(straps[i], straps[i + 1], x - i);
        const float lift = strap * std::clamp((12 - samples.row(q)) / 6, 0.f, 1.f);
        return {q.x * push, .005f * lift, q.z * (push + .06f * lift)};
    }
};
} // namespace rpc
