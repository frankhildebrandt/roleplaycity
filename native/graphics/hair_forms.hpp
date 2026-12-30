#pragma once

#include "body_hair.hpp"

#include <raymath.h>

#include <algorithm>
#include <array>
#include <cmath>
#include <initializer_list>
#include <string>

namespace rpc::hair {
// Where hair grows and which way it lies. All places refer to the joints of the unshaped figure, so both
// bodies and every build share the same forms.
class Body {
  public:
    struct Spot {
        Vector3 place, normal;
        float across, up;               // shares of the shoulder width and of the way from hip to shoulder
        float side;                     // minus one or one
        float upperArm, forearm, leg, trunk;
        float front, back;
    };

    explicit Body(const Pose& pose) {
        const auto pivot = [&](const std::string& name) {
            const auto [x, y, z] = pose.pivot(name);
            return Vector3{std::abs(x), y, z};
        };
        shoulder = pivot("upperarm_l");
        elbow = pivot("lowerarm_l");
        wrist = pivot("hand_l");
        hip = pivot("thigh_l");
        knee = pivot("calf_l");
        ankle = pivot("foot_l");
        for (int i = 0; i < 2; ++i) {
            const std::string end = i ? "_r" : "_l";
            const std::array<const char*, limbs> names{"upperarm", "lowerarm", "thigh", "calf"};
            for (int n = 0; n < limbs; ++n)
                bones[n][i] = static_cast<float>(pose.index(names[n] + end));
        }
        trunk = shoulder.y - hip.y;
        leg = hip.y - ankle.y;
    }

    // Skip triangles that no form of this area can reach.
    bool near(Area area, Vector3 p) const {
        const float up = (p.y - hip.y) / trunk;
        switch (area) {
        case Area::chest:
        case Area::back: return up > 0.0f && up < 1.2f && std::abs(p.x) < 1.35f * shoulder.x;
        case Area::arms: return std::abs(p.x) > 0.8f * shoulder.x && p.y > elbow.y - 0.09f;
        case Area::forearms: return std::abs(p.x) > shoulder.x && p.y < elbow.y + 0.09f && p.y > wrist.y - 0.05f;
        case Area::buttocks: return up > -0.42f && up < 0.22f && p.z > -0.05f;
        case Area::legs: return up < 0.1f && p.y > 0.05f;
        case Area::intimate: return up > -0.45f && up < 0.34f && std::abs(p.x) < 1.1f * shoulder.x;
        }
        return false;
    }

    Spot spot(Vector3 p, Vector3 n, const std::array<float, 4>& joints, const std::array<float, 4>& weights) const {
        std::array<float, limbs> share{};
        for (int i = 0; i < 4; ++i)
            for (int limb = 0; limb < limbs; ++limb)
                if (joints[i] == bones[limb][0] || joints[i] == bones[limb][1]) share[limb] += weights[i];
        Spot s{p, n, std::abs(p.x) / shoulder.x, (p.y - hip.y) / trunk, p.x < 0 ? -1.0f : 1.0f,
               share[0], share[1], share[2] + share[3], 0, ramp(0.05f, 0.5f, -n.z), ramp(0.05f, 0.5f, n.z)};
        s.trunk = std::max(0.0f, 1 - s.upperArm - s.forearm - share[3]);
        return s;
    }

    float density(Area area, int form, const Spot& s) const {
        switch (area) {
        case Area::chest: return s.front * (1 - ramp(0.35f, 0.75f, s.upperArm)) * chest(form, s.side * s.across, s.up);
        case Area::back: return s.back * (1 - ramp(0.45f, 0.85f, s.upperArm)) * back(form, s.side * s.across, s.up);
        case Area::arms: return ramp(0.25f, 0.7f, s.upperArm) * limb(form, s, share(shoulder.y, elbow.y, s));
        case Area::forearms: return ramp(0.35f, 0.8f, s.forearm) * limb(form, s, share(elbow.y, wrist.y, s));
        case Area::buttocks: return buttocks(form, s);
        case Area::legs: return legs(form, s);
        case Area::intimate: return intimate(form, s);
        }
        return 0;
    }

    // Forms with a clean outline are cut with a trimmer. Their hair stands closer and never grows over the edge.
    static bool trimmed(Area area, int form) {
        switch (area) {
        case Area::chest: return form >= 7;
        case Area::back: return form >= 7;
        case Area::arms:
        case Area::forearms: return form >= 6;
        case Area::buttocks: return form >= 6;
        case Area::legs: return form >= 7;
        case Area::intimate: return form >= 6;
        }
        return false;
    }

    // Always lies in the plane of the skin.
    Vector3 flow(Area area, const Spot& s) const {
        Vector3 d{0, -1, 0};
        switch (area) {
        case Area::chest: d.x = s.side * (s.up > 0.62f ? 0.45f : -0.75f) * std::min(1.0f, 2.5f * s.across); break;
        case Area::back: d.x = -0.45f * s.side * std::min(1.0f, 2.0f * s.across); break;
        case Area::arms: d = mirrored(elbow - shoulder, s.side) + Vector3{0, 0, 0.09f}; break;
        case Area::forearms: d = mirrored(wrist - elbow, s.side) + Vector3{0.08f * s.side, -0.05f, 0}; break;
        case Area::buttocks: d.x = 0.55f * s.side; break;
        case Area::legs: d = mirrored(ankle - hip, s.side) + Vector3{0, 0, 0.18f * leg}; break;
        case Area::intimate:
            // Away from the middle on all sides, so the hair comes out at the edges of the briefs.
            d = {1.35f * s.place.x, s.place.y - middle(), 0};
            if (s.across < 0.10f && s.up > 0.05f) d = {0.4f * s.place.x, 0.1f, 0};
            break;
        }
        d = d - s.normal * Vector3DotProduct(d, s.normal);
        if (Vector3Length(d) < 0.0001f) d = Vector3CrossProduct(s.normal, {1, 0, 0});
        return Vector3Normalize(d);
    }

  private:
    static constexpr int limbs = 4;
    Vector3 shoulder, elbow, wrist, hip, knee, ankle;
    std::array<std::array<float, 2>, limbs> bones{};
    float trunk, leg;

    static float ramp(float from, float to, float x) {
        const float t = std::clamp((x - from) / (to - from), 0.0f, 1.0f);
        return t * t * (3 - 2 * t);
    }
    static float band(float x, float from, float to, float soft) {
        return ramp(from - soft, from + soft, x) * (1 - ramp(to - soft, to + soft, x));
    }
    static float bell(float x, float width) { return std::exp(-(x * x) / (width * width)); }
    static Vector3 mirrored(Vector3 d, float side) { return {d.x * side, d.y, d.z}; }

    // A sharp outline, as if cut with a trimmer.
    static float heart(float x, float y) {
        const float r = x * x + y * y - 1;
        return r * r * r - x * x * y * y * y < 0 ? 1.0f : 0.0f;
    }

    static bool inside(float x, float y, std::initializer_list<Vector2> outline) {
        bool within = false;
        auto last = *(outline.end() - 1);
        for (const auto p : outline) {
            if ((p.y > y) != (last.y > y) && x < (last.x - p.x) * (y - p.y) / (last.y - p.y) + p.x) within = !within;
            last = p;
        }
        return within;
    }

    static float bolt(float x, float y) {
        return inside(x, y, {{0.05f, 1}, {-0.62f, -0.12f}, {-0.08f, -0.12f}, {-0.35f, -1}, {0.62f, 0.22f}, {0.12f, 0.22f}, {0.60f, 1}});
    }

    static float stripes(float x, float count) { return std::cos(2 * PI * count * x) > -0.15f ? 1.0f : 0.0f; }

    static float share(float from, float to, const Spot& s) { return (from - s.place.y) / (from - to); }

    // The gaps between six bare blocks look like the lines of a trained belly.
    static float muscles(float across, float up) {
        const float row = (up - 0.285f) / 0.105f, column = (across - 0.19f) / 0.135f;
        if (row < 0 || row >= 3) return 1;
        const float x = column, y = 2.95f * (row - std::floor(row) - 0.5f);
        return x * x * x * x + y * y * y * y < 1 ? 0.0f : 1.0f;
    }

    float middle() const { return hip.y - 0.10f * trunk; }

    static float trail(float across, float up) { return bell(across, 0.13f) * band(up, 0.02f, 0.62f, 0.03f); }

    static float chest(int form, float x, float up) {
        const float across = std::abs(x), carpet = band(up, 0.03f, 1.02f, 0.04f);
        const float breast = band(up, 0.52f, 0.95f, 0.07f);
        const float fan = breast * (1 - ramp(0.55f, 0.95f, across));
        switch (form) {
        case 2: return breast * bell(across, 0.30f);
        case 3: return fan;
        case 4: return std::max(0.85f * fan, trail(across, up));
        case 5: return std::max({0.85f * fan, trail(across, up), 0.42f * bell(across, 0.55f) * band(up, 0.04f, 0.6f, 0.05f)});
        case 6: return carpet;
        case 7: return heart(across / 0.60f, (up - 0.70f) / 0.19f);
        case 8: return band(across, 0.16f, 0.40f, 0.015f) * band(up, 0.03f, 0.97f, 0.02f);
        case 9: return carpet * (1 - heart(across / 0.46f, (up - 0.72f) / 0.15f));
        case 10: return carpet * muscles(across, up);
        case 11: return bolt(x / 0.62f, (up - 0.62f) / 0.33f);
        case 12: return inside(x, up, {{-0.06f, 0.92f}, {-0.06f, 0.48f}, {-0.32f, 0.48f}, {0, 0.27f}, {0.32f, 0.48f},
                                       {0.06f, 0.48f}, {0.06f, 0.92f}});
        case 13: return carpet * stripes(up, 9);
        default: return 0;
        }
    }

    static float back(int form, float x, float up) {
        const float across = std::abs(x), carpet = band(up, 0.02f, 1.05f, 0.04f);
        const float shoulders = band(up, 0.74f, 1.05f, 0.08f) * ramp(0.25f, 0.6f, across);
        const float upper = band(up, 0.55f, 1.02f, 0.08f);
        const float tail = band(up, 0.02f, 0.34f, 0.04f) * (1 - ramp(0.10f, 0.32f, across - 0.35f * (up - 0.02f)));
        switch (form) {
        case 2: return shoulders;
        case 3: return upper;
        case 4: return tail;
        case 5: return std::max({0.9f * shoulders, tail, 0.45f * upper, 0.55f * bell(across, 0.16f) * band(up, 0.05f, 1.0f, 0.05f)});
        case 6: return carpet;
        case 7: {
            // Two wings with a feathered lower edge, open at the spine.
            const float low = 0.38f + 0.42f * std::abs(across - 0.38f) + 0.035f * std::cos(34.0f * across);
            const float high = 0.99f - 0.55f * std::abs(across - 0.62f);
            return across > 0.13f && across < 1.0f && up > low && up < high ? 1.0f : 0.0f;
        }
        case 8: return heart(across / 0.62f, (up - 0.66f) / 0.21f);
        case 9: return carpet * (1 - heart(across / 0.52f, (up - 0.68f) / 0.175f));
        case 10: return bolt(x / 0.62f, (up - 0.62f) / 0.33f);
        case 11: return across > 0.12f ? carpet : 0.0f;
        case 12: return carpet * stripes(up, 9);
        default: return 0;
        }
    }

    static float limb(int form, const Spot& s, float down) {
        const float outside = ramp(-0.25f, 0.55f, s.normal.x * s.side + 0.35f * s.normal.z);
        switch (form) {
        case 2: return 0.22f;
        case 3: return 0.75f * outside;
        case 4: return 0.35f + 0.35f * outside;
        case 5: return 1.0f;
        case 6: return stripes(down, 4);
        case 7: return s.normal.x * s.side + 0.35f * s.normal.z > 0.86f ? 0.0f : 0.9f;
        default: return 0;
        }
    }

    float legs(int form, const Spot& s) const {
        const float down = (hip.y - s.place.y) / leg; // zero at the hip, one at the ankle
        const float kneeAt = (hip.y - knee.y) / leg;
        const float skin = ramp(0.3f, 0.8f, s.leg) * (1 - ramp(0.97f, 1.04f, down));
        const float thigh = ramp(0.04f, 0.16f, down), shin = ramp(kneeAt - 0.06f, kneeAt + 0.05f, down);
        const float cap = 1 - 0.75f * bell(down - kneeAt, 0.05f) * ramp(0.1f, 0.6f, -s.normal.z);
        const float outside = s.normal.x * s.side;
        switch (form) {
        case 2: return 0.22f * skin * thigh;
        case 3: return 0.8f * skin * shin;
        case 4: return skin * cap * std::max(0.8f * shin, 0.42f * thigh * (0.6f + 0.4f * ramp(-0.6f, 0.4f, outside)));
        case 5: return 0.8f * skin * thigh * cap;
        case 6: return skin * ramp(0.0f, 0.06f, down);
        case 7: return skin * band(down, kneeAt + 0.10f, 0.96f, 0.008f);
        case 8: return skin * ramp(0.02f, 0.06f, down) * ramp(0.86f, 0.93f, outside);
        case 9: return skin * thigh * stripes(down, 9);
        case 10: return outside > 0.88f ? 0.0f : skin * ramp(0.0f, 0.06f, down);
        case 11: return outside > 0 ? skin * bolt(s.normal.z / 0.95f, (0.27f - down) / 0.19f) : 0.0f;
        default: return 0;
        }
    }

    static float buttocks(int form, const Spot& s) {
        const float cheeks = s.back * (1 - s.upperArm - s.forearm) * band(s.up, -0.30f, 0.09f, 0.05f);
        switch (form) {
        case 2: return 0.22f * cheeks;
        case 3: return cheeks * (0.30f + 0.55f * bell(s.across, 0.33f));
        case 4: return 0.8f * cheeks;
        case 5: return cheeks;
        case 6: return cheeks * heart((s.across - 0.47f) / 0.30f, (s.up + 0.10f) / 0.13f);
        case 7: return cheeks * (1 - heart((s.across - 0.47f) / 0.24f, (s.up + 0.10f) / 0.105f));
        default: return 0;
        }
    }

    // The skin ends at the briefs, which stay opaque. Only what grows beside and above them can be seen.
    float intimate(int form, const Spot& s) const {
        const float x = s.place.x / (0.70f * shoulder.x), y = (s.place.y - middle()) / (0.30f * trunk);
        const float away = std::sqrt(x * x + y * y);
        const float open = (1 - s.upperArm - s.forearm) * (1 - ramp(0.35f, 0.8f, s.normal.z));
        const float line = trail(s.across, s.up) * (s.up < 0.30f ? 1.0f : 0.0f);
        switch (form) {
        case 2: return 0.40f * open * (1 - ramp(0.55f, 0.95f, away));
        case 3: return open * std::max(line, 0.45f * (1 - ramp(0.55f, 0.95f, away)));
        case 4: return open * std::max(0.8f * line, 1 - ramp(0.75f, 1.15f, away));
        case 5: return open * std::max(line, 1 - ramp(1.05f, 1.50f, away));
        case 6: return s.across < 0.075f && s.up < 0.36f ? open : 0.0f;
        default: return 0;
        }
    }
};
} // namespace rpc::hair
