#pragma once

#include "polar_grid.hpp"
#include "shirt_fit.hpp"

namespace rpc {
// Measure a garment around both shoulder joints. A shirt records its outermost cloth. A vest records its
// lining and lies down on the shirt instead of standing off behind the shoulder.
class ArmRoom {
    static constexpr float reach = .20f;
    shirt::Arm arm;
    std::array<PolarGrid<72, 14>, 2> sides;

    // Turn the axis of the joint upright. Rows run from the sleeve towards the neck.
    Offset local(const Offset& p) const {
        return {p.y - arm.shoulder.y, std::abs(p.x), p.z - arm.shoulder.z};
    }

  public:
    ArmRoom(int body, const std::vector<float>& points, const std::vector<unsigned short>& indices,
            bool lining = false)
        : arm(body == 2 ? shirt::female : shirt::male),
          sides{{{arm.shoulder.x + .04f, reach}, {arm.shoulder.x + .04f, reach}}} {
        for (std::size_t i = 0; i + 2 < indices.size(); i += 3) {
            std::array<Offset, 3> p;
            bool right = false;
            for (int k = 0; k < 3; ++k) {
                const float* q = &points[3 * indices[i + k]];
                p[k] = local({q[0], q[1], q[2]});
                right = q[0] > 0;
            }
            sides[right].add(p, lining);
        }
    }

    // Replace the measured lining with the distance it may move inwards. The smallest gap nearby counts,
    // which keeps folds and piping above the shirt.
    void settle(const ArmRoom& under) {
        for (int side = 0; side < 2; ++side) {
            auto& grid = sides[side];
            auto gap = grid.radius;
            for (int j = 0; j < grid.rows; ++j)
                for (int i = 0; i < grid.columns; ++i) {
                    const float inner = under.sides[side].radius[j][i], outer = grid.radius[j][i];
                    gap[j][i] = !outer ? 1 : inner ? std::clamp(outer - inner - .007f, 0.f, .035f) : 0;
                }
            for (int j = 0; j < grid.rows; ++j)
                for (int i = 0; i < grid.columns; ++i) {
                    float least = .035f;
                    for (int y = std::max(0, j - 2); y <= std::min(grid.rows - 1, j + 2); ++y)
                        for (int x = i - 4; x <= i + 4; ++x) least = std::min(least, gap[y][grid.wrap(x)]);
                    grid.radius[j][i] = least;
                }
            grid.blur(8);
        }
    }

    // Only the top and the back of the shoulder give way. The chest and the underarm keep their cut.
    Offset at(const Offset& p) const {
        const Offset q = local(p);
        const float r = std::hypot(q.x, q.z);
        if (r < .03f) return {};
        const float behind = shirt::fade(-.03f, .02f, q.z) * shirt::fade(-.10f, -.04f, q.x);
        const float outer = shirt::fade(arm.shoulder.x - .085f, arm.shoulder.x - .045f, std::abs(p.x));
        const float move = -behind * outer * sides[p.x > 0].at(q) / r;
        return {0, q.x * move, q.z * move};
    }
};
} // namespace rpc
