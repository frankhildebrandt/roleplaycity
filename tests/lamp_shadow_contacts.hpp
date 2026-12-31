#pragma once

#include "lamp_shadow_atlas.hpp"

namespace fixture {
// Intersect a downward cube ray with an upright cylinder. Clip the chord to its top and foot.
struct Cylinder {
    vec3 centre;
    float depth, radius, height;

    float operator()(vec3 d) const {
        float a = d.x * d.x + d.z * d.z, b = dot(centre, d);
        float gap = b * b - a * (dot(centre, centre) - radius * radius);
        if (gap < 0 || a == 0) return depth;
        float halfChord = std::sqrt(gap);
        float first = std::max(depth - height, (b - halfChord) / a);
        return first <= (b + halfChord) / a ? std::min(first, depth) : depth;
    }
};

struct Contact {
    float mean = 0, weakest = 1;
    int taps = 0;
};

// Find the darkest point 10 mm past the foot, across the shadow and at nine sub-texel positions.
inline Contact behind(LampProbe& atlas, float depth, float radius, float height) {
    Contact result;
    for (int x = 0; x < 3; ++x)
        for (int z = 0; z < 3; ++z) {
            vec3 c{x * 0.008f, 0, 0.35f + z * 0.008f};
            atlas.hit = Cylinder{c, depth, radius, height};
            vec3 along = unit(c), across{along.z, 0, -along.x};
            vec3 at = c + along * (radius + 0.010f);
            at.y = -depth;
            float peak = 0;
            for (int mm = -60; mm <= 60; mm += 2) {
                float open = atlas.sample(at + across * (mm * 0.001f), {0, 1, 0}, 1.2f);
                peak = std::max(peak, 1 - open);
                result.taps += atlas.taps;
            }
            result.mean += peak / 9;
            result.weakest = std::min(result.weakest, peak);
        }
    return result;
}

// Compare the floor 10 mm either side of the projected free edge, 10 mm behind a 40 mm thick door.
inline float doorContrast(LampProbe& atlas) {
    float contrast = 0;
    for (int i = 0; i < 3; ++i)
        for (int j = 0; j < 3; ++j) {
            float x = i * 0.008f, z = 0.35f + j * 0.008f;
            atlas.hit = [=](vec3 d) {
                if (d.z <= 0) return 2.4f;
                float t = z / d.z, at = t * d.x;
                return t > 0.4f && t < 2.4f && at >= x - 0.90f && at <= x ? t : 2.4f;
            };
            float back = z + 0.050f, edge = x * back / z;
            auto open = [&](float dx) { return atlas.sample({edge + dx, -2.4f, back}, {0, 1, 0}, 1.2f); };
            contrast += (open(0.010f) - open(-0.010f)) / 9;
        }
    return contrast;
}
} // namespace fixture
