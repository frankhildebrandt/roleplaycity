#pragma once

#include <algorithm>

namespace rpc {
// Keep the same pixels on each mesh when the viewer reverses direction mid-transition.
inline float lodMask(double elapsed, double duration, bool reverse) {
    const auto t = static_cast<float>(std::clamp(elapsed / duration, 0.0, 1.0));
    const float weight = t * t * (3 - 2 * t);
    return reverse ? weight - 2 : 1 + weight;
}
} // namespace rpc
