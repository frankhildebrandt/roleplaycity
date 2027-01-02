#pragma once

#include "shape_field.hpp"

#include <algorithm>
#include <cmath>

namespace rpc {
struct FigureShape {
    float fullness{}, belly{}, hipWidth{}, glutes{}, thighSize{}, armSize{}, thighGap{}, calfSize{};
};

// Displace the skin and each garment in the same space before the first pose. The two rigs have
// different knee and pelvis heights, and their arms point diagonally out in the bind pose.
class FigureField {
  public:
    FigureField(int body, const FigureShape& shape)
        : second(body == 2), mass(scale(shape.fullness, 0.20f)), belly(scale(shape.belly, 0.30f)),
          hips(scale(shape.hipWidth, 0.47f)), seat(scale(shape.glutes, 0.41f)),
          thigh(scale(shape.thighSize, 0.43f)), arm(scale(shape.armSize, 0.50f)),
          gap(scale(shape.thighGap, 0.30f)), calf(scale(shape.calfSize, 0.42f)),
          neutral(!second && mass == 0 && belly == 0 && hips == 0 && seat == 0 && thigh == 0 && arm == 0 && calf == 0) {}

    Offset at(const Offset& p) const {
        if (p.y < 0.23f || p.y > 1.704f) return {};
        const float h = second ? p.y + 0.095f * fade(0, 0.9f, p.y) : p.y;
        const float x = std::abs(p.x);
        if (neutral) return {inside(p.x, x, h), 0, 0};
        const Offset armShift = sleeve(x, p.y, p.z);
        Offset result = armShift + trunk(x + armShift.x, h + armShift.y, p.z + armShift.z);
        result.x += inside(x, x, h);
        if (p.x < 0) result.x = -result.x;
        return result;
    }

  private:
    // The original build slider already covers slender physiques.
    static float scale(float value, float reduction) {
        return std::clamp(value, -1.0f, 1.0f) * (value < 0 ? reduction : 1);
    }
    static float fade(float low, float high, float value) {
        const float t = std::clamp((value - low) / (high - low), 0.0f, 1.0f);
        return (3 - 2 * t) * t * t;
    }
    static float bulge(float h, float low, float peak, float high) {
        return h < peak ? fade(low, peak, h) : 1 - fade(peak, high, h);
    }

    // Move only the inner contour. The centre seam, knees and outer silhouette stay fixed.
    float inside(float lateral, float x, float h) const {
        const float top = 0.884f - 0.16f * std::min(gap, 0.0f);
        if (x >= 0.13f || h <= 0.59f || h >= top) return 0;
        return (gap - 0.55f) * lateral * (1 - fade(0.024f, 0.13f, x)) * bulge(h, 0.59f, 0.761f, top);
    }

    // The shin stays straighter than the back of the calf. Taper through the knee into the thigh.
    Offset lowerLeg(float x, float h, float z) const {
        if (calf == 0 || h <= 0.262f || h >= 0.772f || x >= 0.32f) return {};
        const float amount = calf * bulge(h, 0.262f, 0.47f, 0.772f) * fade(0.040f, 0.115f, x) *
                             (1 - fade(0.236f, 0.32f, x));
        const float axis = (second ? 0.145f : 0.159f) + 0.106f * (0.53f - h);
        const float lateral = 0.046f * fade(-0.080f, 0.088f, x - axis) - 0.017f;
        const float rear = fade(-0.081f, 0.034f, z);
        return {amount * lateral, 0, amount * (0.044f * rear - 0.009f)};
    }

    Offset trunk(float x, float h, float z) const {
        if (x >= 0.435f) return {};
        const float leg = bulge(h, 0.37f, 0.782f, 1.015f);
        const float pelvis = bulge(h, 0.643f, 0.946f, 1.315f);
        const float abdomen = bulge(h, 0.818f, 1.126f, 1.408f);
        const float limb = bulge(h, 0.24f, 0.425f, 0.753f);
        const float torso = fade(0.491f, 1.02f, h) * (1 - fade(1.22f, 1.578f, h));
        const float neck = fade(1.39f, 1.561f, h) * (1 - fade(1.586f, 1.687f, h));
        const float volume = mass * (0.077f * torso + 0.019f * limb + 0.005f * leg + 0.020f * neck);
        const float hip = hips * pelvis, mid = belly * abdomen, upper = leg * thigh;
        const float edge = 1 - fade(0.172f, 0.435f, x);
        const float width = volume + 0.036f * hip + 0.009f * mid + 0.032f * upper;
        const float t = std::min(x / 0.19f, 1.0f);
        const float side = fade(0.055f, 0.166f, x);
        const float dx = (side + (t * (2 - t) - side) * fade(0.739f, 0.91f, h)) * width * edge;
        const float reach = 1 - fade(0.13f, 0.236f + std::max(0.0f, 1.35f - h) * 0.75f, x);
        const float forward = 1 - fade(-0.140f, -0.029f, z);
        const float rear = fade(-0.035f, 0.065f, z);
        const float front = volume + 0.026f * upper + (0.075f * belly + 0.025f * mass) * abdomen;
        // Shape two rounded glute cheeks with a recessed central cleft and soft under-glute fold.
        const float gluteH = bulge(h, 0.78f, 0.89f, 1.095f);
        const float cheek = fade(0.005f, 0.052f, x) * (1 - fade(0.145f, 0.230f, x));
        const float gluteAmp = (second ? 0.024f : 0.0f) + seat * 0.056f;
        const float cleft = (1 - fade(0.0f, 0.032f, x)) * bulge(h, 0.78f, 0.88f, 1.03f);
        const float glute = gluteAmp * gluteH * cheek - std::max(0.0f, gluteAmp) * 0.18f * cleft;
        const float back = volume * 0.70f + 0.024f * upper + glute;
        const float hang = -std::max(0.0f, gluteAmp) * 0.14f * bulge(h, 0.77f, 0.83f, 0.92f) * cheek * rear * edge * reach;
        return Offset{dx, hang, (back * rear - front * forward) * edge * reach} + lowerLeg(x, h, z);
    }

    // Expand across the axis of the upper arm, tapering into the shoulder and mid-forearm.
    Offset sleeve(float x, float y, float z) const {
        const float dx = x - (second ? 0.162f : 0.192f);
        const float dy = y - (second ? 1.354f : 1.454f);
        const float along = 0.665f * dx - 0.747f * dy;
        const float radius = 0.747f * dx + 0.665f * dy;
        if (x <= 0.145f || along <= -0.082f || along >= 0.398f) return {};
        const float mask = fade(0.145f, 0.223f, x) * (1 - fade(0.064f, 0.18f, std::abs(radius)));
        const float gain = (0.49f * mass + 0.47f * arm) * mask * bulge(along, -0.082f, 0.145f, 0.398f);
        const float outward = gain * radius / (1 + 140 * radius * radius);
        return {0.747f * outward, 0.665f * outward, (z + 0.021f) * gain};
    }

    bool second;
    float mass, belly, hips, seat, thigh, arm, gap, calf;
    bool neutral;
};
} // namespace rpc
