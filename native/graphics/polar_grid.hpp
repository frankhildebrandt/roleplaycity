#pragma once

#include "shape_field.hpp"

#include <algorithm>
#include <array>
#include <cmath>
#include <numbers>
#include <vector>

namespace rpc {
// Sample the distance of a garment from an axis, in rows of one centimetre. The axis is y through the
// origin, the first row lies at y = top and the following ones below it.
template <int Columns, int Rows>
class PolarGrid {
  public:
    static constexpr int columns = Columns, rows = Rows;
    using Grid = std::array<std::array<float, columns>, rows>;
    Grid radius{};

    PolarGrid(float top, float reach) : top(top), reach(reach) {}

    static int wrap(int i) { return (i + columns) % columns; }

    // Keep the innermost cloth of a lining and the outermost of anything beneath it.
    void add(std::array<Offset, 3> p, bool lining) {
        std::sort(p.begin(), p.end(), [](const Offset& a, const Offset& b) { return a.y > b.y; });
        const int first = std::max(0, int(std::ceil(row(p[0])))), last = std::min(rows - 1, int(std::floor(row(p[2]))));
        for (int j = first; j <= last; ++j) {
            const float y = top - j * .01f;
            auto cut = [&](const Offset& a, const Offset& b) {
                return a.y == b.y ? b : a + (b - a) * std::clamp((a.y - y) / (a.y - b.y), 0.f, 1.f);
            };
            segment(j, cut(p[0], p[2]), y > p[1].y ? cut(p[0], p[1]) : cut(p[1], p[2]), lining);
        }
    }

    // Buckles and buttons can stand between the samples. Record each corner in the four around it.
    void stud(const Offset& p) {
        const float r = std::hypot(p.x, p.z), h = row(p), c = column(p.x, p.z);
        if (r < .03f || r > reach || h < 0 || h > rows - 1) return;
        for (int j : {int(h), int(std::ceil(h))})
            for (int i : {int(c), int(c) + 1}) radius[j][wrap(i)] = std::max(radius[j][wrap(i)], r);
    }

    // Share a value with the direct neighbours so that seams, pockets and studs travel together.
    void blur(int times) {
        for (int n = 0; n < times; ++n) {
            const Grid prev = radius;
            for (int j = 0; j < rows; ++j)
                for (int i = 0; i < columns; ++i)
                    radius[j][i] = .2f * (prev[j][i] + prev[std::max(0, j - 1)][i] + prev[std::min(rows - 1, j + 1)][i] +
                                          prev[j][wrap(i - 1)] + prev[j][wrap(i + 1)]);
        }
    }

    // Read between the samples. Points beyond the grid count as empty.
    float at(const Offset& p) const {
        const float r = std::hypot(p.x, p.z), h = row(p);
        if (r < .03f || r > reach || h <= 0 || h >= rows - 1) return 0;
        const float c = column(p.x, p.z);
        const int i = int(c), j = int(h);
        auto span = [&](int row) { return std::lerp(radius[row][wrap(i)], radius[row][wrap(i + 1)], c - i); };
        return std::lerp(span(j), span(j + 1), h - j);
    }

    float row(const Offset& p) const { return (top - p.y) * 100; }

  private:
    static constexpr float turn = 2 * std::numbers::pi_v<float>;
    float top, reach;

    static float column(float x, float z) {
        const float angle = std::atan2(z, x) / turn;
        return (angle < 0 ? angle + 1 : angle) * columns;
    }

    // Walk the short way round between both ends of a cut through one triangle.
    void segment(int row, Offset a, Offset b, bool lining) {
        if (std::max(std::hypot(a.x, a.z), std::hypot(b.x, b.z)) > reach) return;
        float from = column(a.x, a.z), to = column(b.x, b.z);
        if (to - from > columns / 2) from += columns;
        if (from - to > columns / 2) to += columns;
        if (from > to) {
            std::swap(from, to);
            std::swap(a, b);
        }
        const float area = a.x * b.z - a.z * b.x;
        for (int i = int(std::ceil(from)); i <= int(std::floor(to)); ++i) {
            const float angle = i * turn / columns, x = std::cos(angle), z = std::sin(angle);
            const float across = x * (b.z - a.z) - z * (b.x - a.x);
            if (std::abs(across) < 1e-7f) continue;
            const float r = area / across;
            float& sample = radius[row][wrap(i)];
            if (r > .03f && (!sample || (lining ? r < sample : r > sample))) sample = r;
        }
    }
};
} // namespace rpc
