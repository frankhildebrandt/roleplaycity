#pragma once

#include <algorithm>
#include <cmath>
#include <cstddef>
#include <vector>

namespace rpc {
// The sparse attribute names each strip by a signed number (front or back) and gives
// its folded cross section. Follow the coat down to the last contact, then hang free.
inline void hangFringe(std::vector<float>& points, std::vector<float>& zip, const std::vector<float>& strands,
                       std::vector<float>& normals) {
    std::vector<std::size_t> order;
    for (std::size_t i = 0; i < strands.size() / 2; ++i)
        if (strands[2 * i] != 0) order.push_back(i);
    std::stable_sort(order.begin(), order.end(), [&](std::size_t a, std::size_t b) {
        if (strands[2 * a] != strands[2 * b]) return strands[2 * a] < strands[2 * b];
        return points[3 * a + 1] > points[3 * b + 1];
    });
    float group = 0, open = 0;
    for (const auto i : order) {
        if (group != strands[2 * i]) {
            group = strands[2 * i];
            open = 0;
        }
        const float side = std::copysign(1.f, group);
        const float relief = strands[2 * i + 1];
        float& z = points[3 * i + 2];
        open = std::max(open, side * z - relief);
        // The free part is vertical. Keep the crosswise fold, dropping the slope inherited
        // from the chest only where the strip has left its backing.
        if (open + relief - side * z > .002f) {
            float* normal = &normals[3 * i];
            const float length = std::hypot(normal[0], normal[2]);
            if (length > .001f) {
                normal[0] /= length;
                normal[1] = 0;
                normal[2] /= length;
            }
        }
        z = side * (open + relief);
        // The entire strip hangs from the stationary yoke above the first button.
        zip[2 * i] = zip[2 * i + 1] = 0;
    }
}
} // namespace rpc
