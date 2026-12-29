#pragma once

#include "torso_shape.hpp"

namespace rpc {
class JacketPanel;
struct ShirtFit {
    float sleeve{};
    bool dress{};
    bool shirt{};
    bool jacket{};
    bool fitted{};
    const JacketPanel* under{};
    float allowance{};
};

namespace shirt {
inline float fade(float a, float b, float v) { return std::clamp((v - a) / (b - a), 0.f, 1.f); }

// Keep front detail visible in the opening. Only the raised collar and the cloth under
// the lapels need to turn in. Separate bra straps stay in their own layer.
inline void lapels(Offset& p, float down, float blend) {
    const float panel = fade(.025f, .058f, p.x) * blend;
    const float chest = fade(.25f, .17f, down);
    const float neck = fade(.085f, -.024f, down);
    const float depth = .157f + .030f * chest - .065f * neck - 2.4f * p.x * p.x;
    p.z += panel * std::max(0.f, -p.z - depth);
}

// Fit excess cloth to the rib, waist and hip sections of each adult block, in metres.
// Keep a close-fitting bodice at its natural width. Leave room for dress folds in a stride.
inline void waist(Offset& p, float down, float blend, bool female, bool dress) {
    const float ribs = female ? fade(.225f, .135f, down) : fade(.285f, .150f, down);
    const float hips = female ? fade(.234f, .435f, down) : fade(.310f, .455f, down);
    const float width = (female ? .123f + .055f * hips : .142f + .024f * hips) + .027f * ribs;
    const float back = female ? .032f + .023f * ribs + .074f * fade(.27f, .415f, down)
                              : .069f + .017f * ribs + .035f * fade(.335f, .420f, down);
    const float centre = female ? -.052f + .027f * hips : -.033f + .01f * hips;
    const float x = p.x / (dress ? .925f * width : width);
    const float z = (p.z - centre) / (p.z > centre ? back - centre : centre + .159f);
    const float radius = std::sqrt(x * x + z * z);
    if (radius > 1) {
        const float amount = blend * fade(.125f, .175f, down) * fade(.027f, .070f, p.x);
        const float side = std::max(amount, blend * fade(.1f, .165f, down) * fade(-.045f, .020f, p.z));
        p = p - Offset{p.x, 0, p.z - centre} * (side * (1 - 1 / radius));
    }
}
} // namespace shirt

// Ease a loose sleeve towards the two arm bones in the neutral bind pose. The jacket and
// the shirt then receive the same body morphs and skeletal pose, including at the elbow.
inline void tuckShirt(std::vector<float>& positions, int body, ShirtFit fit) {
    const float sleeve = fit.sleeve;
    // Swim tops and bras share a cut edge with exposed skin. Moving that edge opens a hole.
    if (sleeve == 0 || fit.fitted) return;
    struct Arm {
        Offset shoulder, elbow, wrist;
        float hip;
    };
    // Right arm and pelvis pivots of the two adult rigs in metres. The left arm is mirrored.
    constexpr Arm male{{.192f, 1.454f, -.022f}, {.363f, 1.259f, -.020f}, {.498f, 1.129f, -.211f}, .984f};
    constexpr Arm female{{.163f, 1.354f, -.022f}, {.328f, 1.173f, -.026f}, {.443f, 1.047f, -.168f}, .892f};
    const Arm& arm = body == 2 ? female : male;
    using shirt::fade;
    auto dot = [](Offset a, Offset b) { return a.x * b.x + a.y * b.y + a.z * b.z; };
    for (std::size_t i = 0; i + 2 < positions.size(); i += 3) {
        Offset p{std::abs(positions[i]), positions[i + 1], positions[i + 2]};
        if (fit.dress && p.y < arm.hip - .045f) continue;
        if (fit.dress && p.y > arm.shoulder.y - .035f && p.x > .09f) {
            const float fan = fade(-.035f, .022f, p.y - arm.shoulder.y) * fade(.09f, .126f, p.x);
            p = p + (arm.shoulder - p) * (.93f * fan);
        }
        if (fit.shirt) {
            const float ridge = fade(.067f, .103f, p.x) * fade(.028f, .076f, p.y - arm.shoulder.y);
            p.y -= .008f * ridge;
        }
        if (sleeve > 0 && p.x > arm.shoulder.x - .03f) {
            auto segment = [&](Offset a, Offset b) {
                const Offset axis = b - a;
                return fade(0, dot(axis, axis), dot(p - a, axis));
            };
            const float upper = segment(arm.shoulder, arm.elbow), lower = segment(arm.elbow, arm.wrist);
            const Offset u = p - (arm.shoulder + (arm.elbow - arm.shoulder) * upper);
            const Offset l = p - (arm.elbow + (arm.wrist - arm.elbow) * lower);
            const bool forearm = dot(l, l) < dot(u, u);
            const Offset radius = forearm ? l : u;
            const float length = forearm ? 1 + lower : upper;
            const float blend = fade(fit.dress ? .027f : .018f, .010f, dot(radius, radius)) *
                                fade(arm.shoulder.x - .03f, arm.shoulder.x + .035f, p.x) *
                                fade(sleeve + .10f, sleeve - .025f, length);
            p = p - radius * ((fit.dress ? .73f : .58f) * blend);
        }
        if (sleeve > 0) {
            const float nape = std::max(fade(.026f, .073f, p.x), fade(0, .063f, arm.shoulder.y - p.y));
            const float across = fade(.31f, .22f, p.x) * fade(.19f, .35f, p.y - arm.hip) * nape;
            p.z -= .016f * across * fade(-.025f, .045f, p.z);
        }
        const float underarm = fade(.09f, .018f, std::abs(p.x - arm.shoulder.x)) *
                               fade(.112f, .045f, std::abs(p.y - arm.shoulder.y + .112f));
        p.z -= .32f * underarm * (p.z - arm.shoulder.z);
        p.y += .014f * underarm;
        p.x -= .037f * underarm;
        const float down = arm.shoulder.y - p.y;
        if (p.x < .245f && down > -.10f && down < .56f) {
            const float release = fit.dress ? fade(-.045f, .012f, p.y - arm.hip) : fade(.56f, .47f, down);
            const float trunk = fade(.245f, .180f, p.x) * release;
            if (fit.shirt || fit.dress) shirt::lapels(p, down, trunk);
            if (down > .125f) shirt::waist(p, down, trunk, body == 2, fit.dress);
        }
        positions[i] = std::copysign(p.x, positions[i]);
        positions[i + 1] = p.y;
        positions[i + 2] = p.z;
    }
}
} // namespace rpc
