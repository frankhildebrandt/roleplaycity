#pragma once

#include "torso_shape.hpp"

namespace rpc {
struct ShirtFit {
    float sleeve{};
    bool dress{};
    bool shirt{};
    bool jacket{};
};

// Fold the sides of a loose shirt under the lapels in bind space. Leave the centre print,
// bra straps, separate arm warmers and the visible portion of a dress in their own layers.
inline void tuckPanels(Offset& p, float down) {
    if (p.x > .245f || down < -.10f || down > .56f) return;
    auto fade = [](float a, float b, float v) { return std::clamp((v - a) / (b - a), 0.f, 1.f); };
    const float body = fade(.245f, .180f, p.x) * fade(.56f, .47f, down);
    const float panel = fade(.025f, .058f, p.x) * body;
    const float chest = fade(.25f, .17f, down);
    const float neck = fade(.105f, -.012f, down);
    const float depth = .157f + .022f * chest - .065f * neck - 2.4f * p.x * p.x;
    p.z += panel * std::max(0.f, -p.z - depth);
    const float waist = body * fade(.092f, .222f, down) * fade(.43f, .27f, down);
    p.z -= .023f * waist * fade(-.04f, .022f, p.z);
    p.x -= .010f * waist * fade(.080f, .145f, p.x);
    p.y -= .014f * panel * fade(.035f, -.035f, down) * fade(.060f, -.010f, p.z);
}

// Ease a loose sleeve towards the two arm bones in the neutral bind pose. The jacket and
// the shirt then receive the same body morphs and skeletal pose, including at the elbow.
inline void tuckShirt(std::vector<float>& positions, int body, ShirtFit fit) {
    const float sleeve = fit.sleeve;
    if (sleeve == 0) return;
    struct Arm {
        Offset shoulder, elbow, wrist;
        float hip;
    };
    // Right arm and pelvis pivots of the two adult rigs in metres. The left arm is mirrored.
    constexpr Arm male{{.192f, 1.454f, -.022f}, {.363f, 1.259f, -.020f}, {.498f, 1.129f, -.211f}, .984f};
    constexpr Arm female{{.163f, 1.354f, -.022f}, {.328f, 1.173f, -.026f}, {.443f, 1.047f, -.168f}, .892f};
    const Arm& arm = body == 2 ? female : male;
    auto fade = [](float a, float b, float v) { return std::clamp((v - a) / (b - a), 0.f, 1.f); };
    auto dot = [](Offset a, Offset b) { return a.x * b.x + a.y * b.y + a.z * b.z; };
    for (std::size_t i = 0; i + 2 < positions.size(); i += 3) {
        Offset p{std::abs(positions[i]), positions[i + 1], positions[i + 2]};
        if (fit.dress && p.y < arm.hip - .045f) continue;
        if (fit.dress && p.y > arm.shoulder.y - .035f && p.x > .09f) {
            const float fan = fade(-.035f, .022f, p.y - arm.shoulder.y) * fade(.09f, .126f, p.x);
            p = p + (arm.shoulder - p) * (.93f * fan);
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
        // Fold a flared peplum at the covered sides and back. Keep the centre of the opening intact.
        const float h = p.y - arm.hip;
        if (sleeve > 0) {
            const float across = fade(.31f, .22f, p.x) * fade(.19f, .35f, h);
            p.z -= .016f * across * fade(-.025f, .045f, p.z);
            const float underarm = fade(.09f, .018f, std::abs(p.x - arm.shoulder.x)) *
                                   fade(.112f, .045f, std::abs(p.y - arm.shoulder.y + .112f));
            p.z -= .32f * underarm * (p.z - arm.shoulder.z);
            p.y += .014f * underarm;
            p.x -= .037f * underarm;
        }
        const float side = std::max(fade(.078f, .158f, p.x), fade(-.050f, .020f, p.z));
        const float waist = side * fade(.307f, .236f, p.x) * fade(-.04f, .015f, h) * fade(.285f, .135f, h);
        p = p - Offset{p.x, 0, p.z + .032f} * ((fit.dress ? .12f : .32f) * waist);
        if (fit.shirt) tuckPanels(p, arm.shoulder.y - p.y);
        positions[i] = std::copysign(p.x, positions[i]);
        positions[i + 1] = p.y;
        positions[i + 2] = p.z;
    }
}
} // namespace rpc
