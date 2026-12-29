#pragma once

#include "figure_shape.hpp"

#include <algorithm>
#include <array>
#include <cmath>
#include <vector>

namespace rpc {
// Store the distance to a plain lining in the unused red channel of a fabric vertex.
// The open top keeps its folds. Both shapes receive identical body morphs and weights.
inline void jacketLining(const std::vector<float>& points, std::vector<float>& mask, int body) {
    if (mask.empty()) mask.resize(points.size());
    const float shoulder = body == 2 ? 1.354f : 1.454f;
    for (std::size_t i = 0; i < points.size(); i += 3) {
        const float x = std::abs(points[i]), down = shoulder - points[i + 1];
        const float front = std::clamp((.164f - x) / .058f, 0.f, 1.f);
        const float chest = std::clamp((.245f - down) / .105f, 0.f, 1.f);
        const float plain = .123f + .016f * chest - 2.6f * x * x;
        mask[i] = front * std::clamp((-points[i + 2] - plain) * .9f / .080f, 0.f, 1.f);
    }
}

// Measure the two front edges separately in the fitted mesh. Intersect edges at 1 cm
// intervals so that sparse panels, asymmetric zips and dense topstitching share one curve.
class JacketFront {
    static constexpr int rows = 90;
    using Edge = std::array<float, rows>;
    Edge left{}, right{};

    static float row(float height) { return height * 100 - 65; }

    static void cross(Edge& edge, const float* a, const float* b) {
        if (a[1] > b[1]) std::swap(a, b);
        const float low = row(a[1]), high = row(b[1]);
        if (low == high || high < 0 || low > rows - 1) return;
        const int first = int(std::round(std::max(low, 0.f)));
        const int last = int(std::round(std::min(high, float(rows - 1))));
        for (int i = first; i <= last; ++i) {
            const float t = std::clamp((i - low) / (high - low), 0.f, 1.f);
            const float x = std::abs(std::lerp(a[0], b[0], t));
            if (x > .02f && x < .20f && std::lerp(a[2], b[2], t) < -.055f)
                edge[i] = edge[i] ? std::min(edge[i], x) : x;
        }
    }

    static float width(const Edge& edge, float y) {
        const float at = std::clamp(row(y), 0.f, float(rows - 1));
        const int i = std::min(int(at), rows - 2);
        if (!edge[i] || !edge[i + 1]) return edge[i] + edge[i + 1];
        return std::lerp(edge[i], edge[i + 1], at - i);
    }

  public:
    JacketFront(const std::vector<float>& points, const std::vector<unsigned short>& indices) {
        for (std::size_t i = 0; i < indices.size(); i += 3) {
            for (int k = 0; k < 3; ++k) {
                const float* a = &points[3 * indices[i + k]];
                const float* b = &points[3 * indices[i + (k + 1) % 3]];
                if (a[0] * b[0] > 0) cross(a[0] < 0 ? left : right, a, b);
            }
        }
    }

    // Jacket prints use bind-space coordinates, leaving UV0 for the two components of
    // the closing motion. Fit both ends of the motion to the same body so that growing
    // the waist never stretches a pocket across the zip or draws a sleeve into a lapel.
    void bind(const std::vector<float>& points, std::vector<float>& uv, const FigureField& field) const {
        for (std::size_t i = 0; i < points.size() / 3; ++i) {
            const float x = points[3 * i], y = points[3 * i + 1], z = points[3 * i + 2];
            uv[2 * i] = uv[2 * i + 1] = 0;
            if (z >= -.057f || x == 0 || std::abs(x) >= .255f) continue;
            const float gap = width(x < 0 ? left : right, y);
            if (!gap) continue;
            const float front = std::clamp((-.057f - z) / .051f, 0.f, 1.f);
            const float seam = std::max(.167f, gap + .055f);
            const float side = std::clamp((seam - std::abs(x)) / (seam - gap - .020f), 0.f, 1.f);
            if (side == 0) continue;
            const float share = front * side * side * (3 - 2 * side);
            const float shift = -std::copysign((gap + .010f) * share, x);
            const float radius = std::max(.036f, -.044f - z);
            const float bend = std::max(0.f, -shift * (2 * x + shift));
            const float edge = std::min(1.f, std::abs(x + shift) / .090f);
            const float roll = std::lerp(.60f, 1.f, edge) * (radius - std::sqrt(radius * radius + bend));
            const float dz = roll + .038f * shift;
            const auto ease = field.at({x + shift, y, z + dz}) - field.at({x, y, z});
            uv[2 * i] = shift + ease.x;
            uv[2 * i + 1] = dz + ease.z;
        }
    }
};
} // namespace rpc
