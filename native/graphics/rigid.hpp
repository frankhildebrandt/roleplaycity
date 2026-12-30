#pragma once

#include "shape_field.hpp"

#include <array>
#include <cmath>
#include <vector>

namespace rpc {
// Finds the rotation that turns one set of offsets closest onto another, by polar decomposition.
class Rigid {
    using Row = std::array<double, 3>;
    std::array<Row, 3> m{};

    static Row cross(const Row& a, const Row& b) {
        return {a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]};
    }

  public:
    // Pair one offset of the original shape with its place in the distorted one.
    void add(const Offset& from, const Offset& to) {
        const Row a{to.x, to.y, to.z}, b{from.x, from.y, from.z};
        for (int i = 0; i < 3; ++i)
            for (int j = 0; j < 3; ++j) m[i][j] += a[i] * b[j];
    }

    // Average the matrix with its inverse transpose until only the rotation is left. Flat shapes have none.
    bool solve() {
        for (int step = 0; step < 24; ++step) {
            const std::array<Row, 3> cofactor{cross(m[1], m[2]), cross(m[2], m[0]), cross(m[0], m[1])};
            const double det = m[0][0] * cofactor[0][0] + m[0][1] * cofactor[0][1] + m[0][2] * cofactor[0][2];
            if (det <= 0) return false;
            // Balance both halves, so that a few steps suffice at any size.
            const double scale = std::cbrt(det);
            for (int i = 0; i < 3; ++i)
                for (int j = 0; j < 3; ++j) m[i][j] = .5 * (m[i][j] / scale + cofactor[i][j] / det * scale);
        }
        return true;
    }

    Offset turn(const Offset& p) const {
        auto row = [&](const Row& r) { return float(r[0] * p.x + r[1] * p.y + r[2] * p.z); };
        return {row(m[0]), row(m[1]), row(m[2])};
    }
};
} // namespace rpc
