#pragma once

#include "shape_field.hpp"

#include <algorithm>
#include <cmath>
#include <vector>

namespace rpc {
// Press the gathers, bows and buckles of trousers onto the outline of a plain waistband, in metres.
// The back tapers from the hips to the hollow of the spine on high rises. Below the waistband
// the outline widens and sets the hanging ends free. An inset holds the skin of the shirt inside the same
// outline and leaves it alone above the waistband and at the wrists, which hang at the same height.
inline void flattenWaist(std::vector<float>& positions, int body, float inset = 0) {
    const bool female = body == 2;
    const float hip = female ? .892f : .984f;
    for (std::size_t i = 0; i + 2 < positions.size(); i += 3) {
        const float height = positions[i + 1] - hip;
        if (height < -.10f) continue;
        const float x = positions[i], z = positions[i + 2] + .026f;
        if (inset > 0 && std::abs(x) > .30f) continue;
        const float room = 2 * std::max(0.f, .002f - height);
        const float rise = std::clamp((height - .045f) / .065f, 0.f, 1.f);
        const float side = female ? .158f + .36f * std::max(0.f, .035f - height) - .016f * rise
                                  : .150f + .50f * std::max(0.f, .015f - height) - .013f * rise;
        const float flare = std::min(std::abs(x), .07f) + std::max(0.f, .035f - height);
        const float back = (female ? .104f - .046f * rise : .109f - .027f * rise) + .24f * flare;
        const float depth = z < 0 ? .112f + .06f * std::max(0.f, height) : back;
        const float across = std::abs(x) / (side + room - inset), along = std::abs(z) / (depth + room - inset);
        const float radius = std::sqrt(across * across + along * along);
        const float held = inset > 0 ? std::clamp((.145f - height) / .045f, 0.f, 1.f) : .97f;
        const float press = held * std::max(0.f, 1 - 1 / std::max(radius, 1.f));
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

// Draw the whole skin and the underwear into the recessed waistband of a skirt or trousers, in metres. The upper edge
// follows rolled() in scripts/characters/underwear/finish.py and meets the trunk. The hips below keep their width.
struct RolledWaist {
    float hip{};

    explicit RolledWaist(int body) : hip(body == 2 ? .892f : .984f) {}

    static float ease(float t) {
        t = std::clamp(t, 0.f, 1.f);
        return t * t * (3 - 2 * t);
    }

    Offset at(const Offset& p) const {
        const float height = p.y - hip;
        const float pull = .095f * ease((.135f - height) / .097f) * ease((height + .080f) / .060f);
        return {-p.x * pull, 0, -(p.z + .005f) * pull};
    }
};
} // namespace rpc
