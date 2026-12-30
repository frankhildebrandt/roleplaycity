#pragma once

#include <cmath>

#include "figure_shape.hpp"
#include "polar_grid.hpp"

namespace rpc {
// Lay a ring of skirt cloth around both thighs, still in the bind pose. It sags between the legs, rests on
// each thigh, falls down the outside and closes underneath. Surplus width settles beside the thigh.
class LapFit {
    static constexpr float centre = -.024f, clearance = .014f;
    static constexpr float quarter = std::numbers::pi_v<float> / 2;
    using Ring = PolarGrid<72, 80>;

    struct Leg {
        float inner, outer, front, back, room;
    };
    struct Point {
        float x, z, nx, nz;
    };

    // Contours of both skins from 20 to 40 cm below the hip, in steps of 5 cm.
    static constexpr std::array<Leg, 5> male{{{.033f, .200f, -.110f, .039f, 0},
                                              {.045f, .207f, -.121f, .038f, 0},
                                              {.058f, .208f, -.116f, .038f, 0},
                                              {.077f, .207f, -.105f, .034f, 0},
                                              {.089f, .206f, -.097f, .030f, 0}}};
    static constexpr std::array<Leg, 5> female{{{.032f, .176f, -.124f, .017f, 0},
                                                {.049f, .182f, -.132f, .017f, 0},
                                                {.056f, .185f, -.129f, .013f, 0},
                                                {.069f, .188f, -.121f, .006f, 0},
                                                {.080f, .196f, -.108f, .004f, 0}}};

    Ring inner;
    std::array<Leg, Ring::rows> legs;
    std::array<float, Ring::rows> width{};

    Leg contour(int body, const FigureField& figure, float build, float hip, float drop) const {
        const auto& knots = body == 2 ? female : male;
        const float t = std::clamp((drop - .20f) / .05f, 0.f, 4.f);
        const int i = std::min(int(t), 3);
        const auto mix = [&](float Leg::* key) { return std::lerp(knots[i].*key, knots[i + 1].*key, t - i); };
        Leg leg{mix(&Leg::inner), mix(&Leg::outer), mix(&Leg::front), mix(&Leg::back), 0};
        const float y = hip - std::min(drop, .40f), middle = .5f * (leg.inner + leg.outer);
        leg.front += figure.at({middle, y, leg.front}).z - build * (build > 0 ? .008f : .013f);
        leg.back += figure.at({middle, y, leg.back}).z;
        const float wider = figure.at({leg.outer, y, centre}).x + build * .009f;
        leg.outer += wider;
        leg.room = clearance + .25f * std::max(0.f, wider);
        return leg;
    }

    // A thigh is a little squarer than an ellipse.
    static float full(float t) { return std::pow(std::max(0.f, t), .8f); }

    // Follow the cloth from the middle of the lap to the middle of the seat.
    static Point trace(const Leg& leg, float cloth, float share, float layer) {
        const float x = .5f * (leg.inner + leg.outer), z = .5f * (leg.front + leg.back);
        const float a = leg.outer - x + leg.room + layer, b = z - leg.front + leg.room + layer;
        const float round = quarter * std::sqrt(.5f * (a * a + b * b));
        const float spare = std::max(0.f, cloth - 2 * x - 2 * round);
        const float spill = std::min(.5f * spare, .07f), sag = .010f + .30f * std::min(spare, .07f);
        const float top = x + round, side = std::hypot(b, spill), rest = side + a + spill + x;
        float s = share * cloth;
        if (cloth < top + rest) s = share * (top + rest);
        else if (s > top) s = top + (s - top) * rest / (cloth - top);
        if (s < x) {
            const float turn = quarter * s / x, dip = std::cos(turn);
            const float slope = sag * std::sin(2 * turn) * quarter / x, size = std::hypot(1.f, slope);
            return {s, z - b + sag * dip * dip, -slope / size, -1 / size};
        }
        if (s < top) {
            const float turn = quarter * (s - x) / round;
            return {x + a * full(std::sin(turn)), z - b * full(std::cos(turn)), std::sin(turn), -std::cos(turn)};
        }
        s -= top;
        if (s < side) return {x + a + spill * s / side, z + b * s / side, b / side, -spill / side};
        return {std::max(0.f, x + a + spill - (s - side)), z + b, 0, 1};
    }

    // Carry the last measured cloth past the hem and up to the waist, where the samples would fade to nothing.
    void extend() {
        auto carry = [&](int from, int to) {
            for (int i = 0; i < Ring::columns; ++i)
                if (!inner.radius[to][i]) inner.radius[to][i] = inner.radius[from][i];
            if (!width[to]) width[to] = width[from];
        };
        for (int j = 1; j < Ring::rows; ++j) carry(j - 1, j);
        for (int j = Ring::rows - 1; j > 0; --j) carry(j, j - 1);
    }

    // A front panel that hangs over the abdomen reaches further along the thigh once it lies down.
    float carry(int row, float share) const {
        const float depth = std::clamp((inner.radius[row][3 * Ring::columns / 4] - .15f) / .089f, 0.f, 1.f);
        const float front = std::max(0.f, std::cos(2 * quarter * share));
        const float over = .72f * depth * depth * (3 - 2 * depth);
        return (over * std::max(0.f, .46f - .01f * row) + .036f) * std::pow(front, .3f);
    }

  public:
    // One cloth point on both legs, still in the bind pose. The share tells how far it belongs to the right one.
    struct Wrap {
        Offset right, left, rightTurn, leftTurn;
        float share;
    };

  private:
    // Crossed legs leave one tight sleeve around both thighs. Its section is a band around two ellipses. The upper
    // one belongs to the right leg and moves across the left one towards the knee. Walk along the band from the top.
    // Both thighs roll inwards around their own axis.
    static Wrap band(const Leg& leg, float cloth, float along, float share, float layer) {
        const float x = .5f * (leg.inner + leg.outer), z = .5f * (leg.front + leg.back);
        const float room = leg.room + layer + .005f;
        const float a = leg.outer - x + room, b = z - leg.front + room;
        const float across = 2 * x - .90f * along, above = .48f * along;
        const float gap = std::hypot(across, above);
        // Past the knee the upper leg hangs in front of the other one.
        const float shin = std::clamp((along - .36f) / .10f, 0.f, 1.f);
        const float tilt = std::lerp(std::atan2(above, across), 2.95f, shin), round = std::sqrt(.5f * (a * a + b * b));
        const float half = 2 * quarter * round + gap, settled = std::clamp(tilt / 1.05f, 0.f, 1.f);
        const float start = -(round * tilt + .5f * gap) * (1 - settled * settled * (3 - 2 * settled));
        const float spill = std::min(.2f * std::max(0.f, cloth - half), .03f);
        const float s = std::remainder(start + share * half, 2 * half);
        const float lean = s < 0 ? tilt : std::lerp(.75f, 1.f, shin) * tilt, way = std::abs(s);
        const float bend = round * (s < 0 ? lean : 2 * quarter - lean);
        const float turn = std::copysign((way < bend ? way : std::max(bend, way - gap)) / round, s);
        const float held = 1 - std::clamp((way - bend) / gap, 0.f, 1.f);
        const float loose = a * (s < 0 ? .9f : 2.2f + shin) * held * (1 - held);
        const auto rolled = [&](float middle, float roll) {
            const float side = std::sin(turn + roll), top = std::cos(turn + roll);
            const float wide = a + loose + spill * side * side;
            return std::array{Offset{middle + wide * side, 0, z - (b + loose) * top}, Offset{side, 0, -top}};
        };
        const auto [right, rightTurn] = rolled(x, -.19f);
        const auto [left, leftTurn] = rolled(-x, .23f);
        return {right, left, rightTurn, leftTurn, held};
    }

  public:
    LapFit(int body, float hip, const FigureField& figure, float build, float underlay, const std::vector<float>& points,
           const std::vector<float>& uv, const std::vector<unsigned short>& indices)
        : inner(hip, 1.2f) {
        auto vertex = [&](std::size_t i) {
            const float* p = &points[3 * indices[i]];
            return Offset{p[0], p[1], p[2] - centre};
        };
        for (std::size_t i = 0; i + 2 < indices.size(); i += 3)
            if (uv[2 * indices[i]] < -.75f) inner.add({vertex(i), vertex(i + 1), vertex(i + 2)}, true);
        for (int j = 0; j < Ring::rows; ++j) {
            legs[j] = contour(body, figure, build, hip, .01f * j);
            legs[j].room += underlay;
            int count = 0;
            for (float r : inner.radius[j]) {
                width[j] += r;
                count += r > 0;
            }
            width[j] = count ? 2 * quarter * width[j] / count : 0;
        }
        extend();
    }

    // The way from the hanging cut to its resting place, together with the change of its normal.
    std::array<Offset, 2> at(const Offset& p, const Offset& normal) const {
        const Offset q{p.x, p.y, p.z - centre};
        const int j = std::clamp(int(std::lround(inner.row(q))), 0, Ring::rows - 1);
        const float r = std::hypot(q.x, q.z), near = inner.at(q);
        if (r < .03f || !width[j]) return {};
        const float share = std::atan2(std::abs(q.x), -q.z) / (2 * quarter);
        const float layer = near ? std::clamp(r - near, 0.f, .05f) : 0;
        const Point to = trace(legs[j], width[j], share, layer);
        const float side = p.x < 0 ? -1.f : 1.f;
        const float facing = (normal.x * q.x + normal.z * q.z) / r;
        const Offset turned{side * to.nx * facing, normal.y, to.nz * facing};
        return {Offset{side * to.x - p.x, -carry(j, share), to.z - p.z}, turned - normal};
    }

    // The same way for legs crossed right over left.
    Wrap crossed(const Offset& p, const Offset& normal) const {
        const Offset q{p.x, p.y, p.z - centre};
        const int j = std::clamp(int(std::lround(inner.row(q))), 0, Ring::rows - 1);
        const float r = std::hypot(q.x, q.z), near = inner.at(q);
        if (r < .03f || !width[j]) return {{}, {}, {}, {}, p.x > 0 ? 1.f : 0.f};
        const float share = std::atan2(q.x, -q.z) / (2 * quarter);
        const float layer = near ? std::clamp(r - near, 0.f, .05f) : 0;
        const float drop = -carry(j, std::abs(share)), facing = (normal.x * q.x + normal.z * q.z) / r;
        Wrap wrap = band(legs[j], width[j], .01f * j, share, layer);
        const auto way = [&](const Offset& to) { return Offset{to.x - p.x, drop, to.z - p.z}; };
        const auto turn = [&](const Offset& to) { return Offset{to.x * facing, normal.y, to.z * facing} - normal; };
        return {way(wrap.right), way(wrap.left), turn(wrap.rightTurn), turn(wrap.leftTurn), wrap.share};
    }
};
} // namespace rpc
