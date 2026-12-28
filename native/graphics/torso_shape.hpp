#pragma once

#include <algorithm>
#include <cmath>
#include <vector>

namespace rpc {
struct TorsoShape {
    int body{};
    float chest{};
    float bust{};
    float neckline{};
    float bustL{};
    float bustR{};
    float liftL{};
    float liftR{};
};

// Fit all layers in the same morphed bind space, in metres below the shoulder. Forward is -Z.
inline void fitTorso(std::vector<float>& positions, std::vector<float>& normals, TorsoShape shape) {
    if (shape.chest == 0 && shape.bust == 0 && shape.neckline == 0 && shape.bustL == 0 && shape.bustR == 0 &&
        shape.liftL == 0 && shape.liftR == 0)
        return;
    if (shape.body != 1 && shape.body != 2) return;
    const bool female = shape.body == 2;
    const float shoulder = female ? 1.35414f : 1.45419f;
    const float centre = female ? -0.058f : -0.036f;
    const float width = female ? 0.190f : 0.210f;
    const float chest = 0.10f * std::clamp(shape.chest, -1.0f, 1.0f);
    const float bust = std::clamp(shape.bust, -1.0f, 1.0f);
    const float depth = bust * (female ? 0.024f + 0.011f * bust : 0.015f + 0.006f * bust);
    const float neckline = std::clamp(shape.neckline, 0.0f, 1.0f);
    const float gather = 0.09f * neckline;
    const float split = 0.3f * std::max(depth, 0.0f) + 0.002f * neckline;
    const float volume = (female ? 0.010f : 0.008f) * (1 - std::abs(depth) / (female ? 0.060f : 0.040f));
    const float lift = 0.009f - 0.006f * neckline;
    struct Adjustment {
        float depth, lift;
    };
    auto adjustment = [&](float size, float height) {
        return Adjustment{split + volume * std::clamp(size, -1.0f, 1.0f),
                          lift * std::clamp(height, -1.0f, 1.0f)};
    };
    const auto left = adjustment(shape.bustL, shape.liftL), right = adjustment(shape.bustR, shape.liftR);

    struct Sample {
        float value, slope;
    };

    // Cubic falloff and its derivative, including reversed intervals.
    auto fade = [](float start, float end, float value) {
        const float t = std::clamp((value - start) / (end - start), 0.0f, 1.0f);
        return Sample{t * t * (3 - 2 * t), 6 * t * (1 - t) / (end - start)};
    };

    for (std::size_t i = 0; i + 2 < positions.size() && i + 2 < normals.size(); i += 3) {
        const float x = positions[i], y = positions[i + 1], z = positions[i + 2];
        const float h = shoulder - y;
        if (h <= 0 || h >= 0.295f || std::abs(x) >= width) continue;

        // Narrow the rib cage influence towards the armholes.
        const float side = std::copysign(1.0f, x);
        const auto ribs = h < 0.120f ? fade(0.045f, 0.120f, h) : fade(0.295f, 0.17f, h);
        const float taper = std::max(0.0f, 0.150f - h);
        const auto flank = fade(width, width - 0.075f, std::abs(x) + 4.5f * taper * taper);
        const float scale = chest * ribs.value * flank.value;
        const float sx = chest * ribs.value * flank.slope * side;
        const float sy = chest * (ribs.value * flank.slope * 9 * taper - ribs.slope * flank.value);

        // Local adjustments and their slopes vanish at the centre, even for opposite settings.
        const float t = (h - 0.135f) / 0.135f;
        const float arc = std::max(0.0f, 1 - t * t);
        const float span = std::abs(x) / width;
        const float q = 1 - span * span * span;
        const Sample panel{q * q, -6 * q * span * span / width};
        const auto front = fade(-0.030f, -0.150f, z);
        const float contour = arc * arc * panel.value * front.value;
        const auto local = x < 0 ? left : right;
        const auto blend = fade(0.035f, 0.190f, std::abs(x));
        if (scale == 0 && contour == 0) continue;
        if (scale == 0 && depth == 0 && neckline == 0 &&
            (blend.value == 0 || (local.depth == 0 && local.lift == 0)))
            continue;

        const auto spine = fade(centre - 0.12f, centre + 0.12f, z);
        const float radius = 0.16f * (spine.value - 0.5f);
        const float rise = 0.016f * neckline + local.lift * blend.value;
        const float projection = depth - split + local.depth * blend.value - rise * t;
        positions[i] += x * (scale - gather * contour);
        positions[i + 1] += rise * contour;
        positions[i + 2] += radius * scale - projection * contour;

        // Apply the cofactor matrix, equivalent to inverse transpose after normalisation.
        const float cx = arc * arc * panel.slope * side * front.value;
        const float cy = 4 * arc * t / 0.135f * panel.value * front.value;
        const float cz = arc * arc * panel.value * front.slope;
        struct Gradient {
            float x, y, z;
        };
        const Gradient dx{1 + scale + x * sx - gather * (contour + x * cx), x * (sy - gather * cy),
                          -x * gather * cz};
        const float slope = contour * blend.slope * side;
        const Gradient dy{rise * cx + local.lift * slope, 1 + rise * cy, rise * cz};
        const Gradient dz{radius * sx - projection * cx - (local.depth - local.lift * t) * slope,
                          radius * sy - projection * cy - rise / 0.135f * contour,
                          1 + 0.16f * spine.slope * scale - projection * cz};
        auto cofactor = [&](Gradient a, Gradient b) {
            return normals[i] * (a.y * b.z - a.z * b.y) + normals[i + 1] * (a.z * b.x - a.x * b.z) +
                   normals[i + 2] * (a.x * b.y - a.y * b.x);
        };
        const float nx = cofactor(dy, dz), ny = cofactor(dz, dx), nz = cofactor(dx, dy);
        const float length = std::sqrt(nx * nx + ny * ny + nz * nz);
        if (length == 0) continue;
        normals[i] = nx / length;
        normals[i + 1] = ny / length;
        normals[i + 2] = nz / length;
    }
}
} // namespace rpc
