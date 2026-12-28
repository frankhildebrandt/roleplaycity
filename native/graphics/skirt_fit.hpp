#pragma once

#include "figure_shape.hpp"

namespace rpc {
// The belt uses the exact body transform. Below the seat, carry that width down the
// hanging panels instead of taking in each side at the knee or between the thighs.
class SkirtField {
    struct Section {
        float width, front, back;
    };

  public:
    SkirtField(const FigureField& figure, float hip) : figure(figure), hip(hip) {
        const auto seat = section(hip - .08f);
        const auto thigh = section(hip - .20f);
        top = {std::max({-.007f, .85f * seat.width, std::lerp(seat.width, thigh.width, 1.45f)}),
               std::min({.006f, seat.front, std::lerp(seat.front, thigh.front, 1.45f)}),
               std::max({-.010f, seat.back, std::lerp(seat.back, thigh.back, 1.45f)})};
        const auto calf = section(hip * .47f);
        lower = {std::max(top.width, 1.4f * calf.width), std::min(top.front, calf.front),
                 std::max(top.back, 1.3f * calf.back)};
    }

    Offset at(const Offset& p) const {
        const float drop = hip - p.y;
        if (drop <= 0) return figure.at(p);
        const float side = curve(p.x / .196f);
        const float depth = .5f + .5f * curve((p.z + .03f) / .134f);
        const float belowThigh = std::max(0.0f, drop - .18f);
        const float knee = curve(belowThigh / .30f);
        const float width = std::lerp(top.width, lower.width, knee);
        const float front = std::lerp(top.front, lower.front, knee);
        const float back = std::lerp(top.back, lower.back, knee);
        const Offset hang{width * side, 0, std::lerp(front, back, depth)};
        const float ease = 1 - .24f * curve(belowThigh / .60f);
        if (drop >= .15f) return hang * ease;
        const float t = drop / .15f;
        const float free = t * t * (3 - 2 * t);
        return figure.at(p) * (1 - free) + hang * free;
    }

  private:
    Section section(float y) const {
        return {figure.at({.19f, y, -.03f}).x, figure.at({.13f, y, -.12f}).z, figure.at({.13f, y, .075f}).z};
    }

    static float curve(float t) {
        t = std::clamp(t, -1.0f, 1.0f);
        return t * (1.5f - .5f * t * t);
    }

    const FigureField& figure;
    float hip;
    Section top, lower;
};
} // namespace rpc
