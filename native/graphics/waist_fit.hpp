#pragma once

#include "shape_field.hpp"

#include <algorithm>
#include <cmath>
#include <vector>

namespace rpc {
// Press the gathers, bows and buckles of trousers onto the outline of a plain waistband, in metres.
// The back tapers from the hips to the hollow of the spine on high rises. Below the waistband
// the outline widens and sets the hanging ends free.
inline void flattenWaist(std::vector<float>& positions, int body) {
    const bool female = body == 2;
    const float hip = female ? .892f : .984f;
    for (std::size_t i = 0; i + 2 < positions.size(); i += 3) {
        const float height = positions[i + 1] - hip;
        if (height < -.10f) continue;
        const float x = positions[i], z = positions[i + 2] + .026f;
        const float room = 2 * std::max(0.f, .002f - height);
        const float rise = std::clamp((height - .045f) / .065f, 0.f, 1.f);
        const float side = female ? .158f + .36f * std::max(0.f, .035f - height) - .016f * rise
                                  : .150f + .50f * std::max(0.f, .015f - height) - .013f * rise;
        const float flare = std::min(std::abs(x), .07f) + std::max(0.f, .035f - height);
        const float back = (female ? .104f - .046f * rise : .109f - .027f * rise) + .24f * flare;
        const float depth = z < 0 ? .112f + .06f * std::max(0.f, height) : back;
        const float across = std::abs(x) / (side + room), along = std::abs(z) / (depth + room);
        const float radius = std::sqrt(across * across + along * along);
        const float press = .97f * std::max(0.f, 1 - 1 / std::max(radius, 1.f));
        positions[i] -= x * press;
        positions[i + 2] -= z * press;
    }
}

// Draw a waistband towards the close-fitting top tucked into it, in metres. Buttons and buckles
// keep their relief because the move fades out over the hips instead of ending at the surface.
struct SnugWaist {
    float hip{};

    explicit SnugWaist(int body) : hip(body == 2 ? .892f : .984f) {}

    Offset at(const Offset& p) const {
        const float z = p.z + .026f, radius = std::sqrt(p.x * p.x + z * z);
        const float t = std::clamp((p.y - hip + .10f) / .12f, 0.f, 1.f);
        if (t == 0 || radius < .02f) return {};
        const float pull = .0055f * (3 - 2 * t) * t * t / radius;
        return {-p.x * pull, 0, -z * pull};
    }
};
} // namespace rpc
