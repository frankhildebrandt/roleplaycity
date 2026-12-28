#pragma once

#include "ink_mesh.hpp"
#include <raymath.h>
#include <algorithm>
#include <cmath>

namespace rpc::tattoos {
// A physical section of the bind mesh. Equal polar angles need not have equal length
// on a calf or an elbow. Integrate the lengths of the cut triangles in angular order.
class Section {
    static constexpr int bins = 64;
    std::array<float, bins + 1> arc{};
    float turns = 0;

    void segment(float a, float b, float length) {
        if (b < a) std::swap(a, b);
        turns += b - a;
        const float start = (a + 1) * bins, end = (b + 1) * bins;
        if (start == end) return;
        for (int i = int(start); i < end; ++i) {
            const float width = std::min(float(i + 1), end) - std::max(float(i), start);
            arc[i % bins + 1] += length * (width / (end - start));
        }
    }

  public:
    void cut(const Map& map, const Face& face, const std::array<Vector2, 3>& polar, float height) {
        Vector3 first{};
        float angle = 0;
        bool found = false;
        for (int i = 0; i < 3; ++i) {
            const int j = (i + 1) % 3;
            const auto a = polar[i], b = polar[j];
            if ((height < a.y) == (height < b.y)) continue;
            const float t = (height - a.y) / (b.y - a.y);
            const auto p =
                Vector3Lerp(map.points[face.corners[i]].position, map.points[face.corners[j]].position, t);
            const float x = std::lerp(a.x, b.x, t);
            if (found) {
                segment(angle, x, Vector3Distance(first, p));
                return;
            }
            first = p;
            angle = x;
            found = true;
        }
    }

    // Reject open rings and branches at the armpit or hip.
    bool close() {
        if (std::abs(turns - 1) > 0.01f) return false;
        for (int i = 1; i <= bins; ++i) {
            if (arc[i] <= 0) return false;
            arc[i] += arc[i - 1];
        }
        return true;
    }

    float circumference() const { return arc.back(); }

    // Retain full turns so triangles crossing the angular origin stay contiguous.
    float phase(float angle) const {
        const float whole = std::floor(angle);
        const float x = (angle - whole) * bins;
        const int i = std::min(int(x), bins - 1);
        return whole + std::lerp(arc[i], arc[i + 1], x - i) / circumference();
    }
};
} // namespace rpc::tattoos
