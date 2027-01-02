#pragma once

#include "torso_shape.hpp"

#include <array>
#include <cstdint>
#include <memory>
#include <span>

namespace rpc {
class ArmRoom;
class Cinch;
class HeadField;
class HipRoom;
class JacketPanel;
class LapFit;
class StrapBed;
// The shapes of other layers are shared, so a fitting beside the frames keeps them alive.
struct ShirtFit {
    float sleeve{};
    bool dress{};
    bool shirt{};
    bool jacket{};
    bool fitted{};
    std::shared_ptr<const JacketPanel> under{};
    float allowance{};
    bool armwear{};
    bool covered{};
    bool trousers{};
    std::shared_ptr<const HipRoom> over{};
    std::shared_ptr<const ArmRoom> shoulders{};
    bool skin{};
    bool cropped{};
    float build{};
    std::shared_ptr<const LapFit> lap{};
    float underlay{};
    bool silhouette{};
    std::shared_ptr<const StrapBed> bed{};
    std::uint64_t arms{};
    std::shared_ptr<const Cinch> cinch{};
    bool harness{};
    bool snug{};
    std::shared_ptr<const HeadField> head{};
    bool projectionOnly{};
    bool rolled{};
    std::shared_ptr<const JacketPanel> exposed{};
    std::shared_ptr<const JacketPanel> foundation{};
    float conformity{};
};

namespace shirt {
struct Arm {
    Offset shoulder, elbow, wrist;
    float hip, chest;
};
// Right arm and pelvis pivots of the two adult rigs in metres, with half the width of a bra front.
// The left arm is mirrored.
constexpr Arm male{{.192f, 1.454f, -.022f}, {.363f, 1.259f, -.020f}, {.498f, 1.129f, -.211f}, .984f, .122f};
constexpr Arm female{{.163f, 1.354f, -.022f}, {.328f, 1.173f, -.026f}, {.443f, 1.047f, -.168f}, .892f, .118f};

// Distance between the skin and the cloth pressed onto the same section, in metres.
constexpr float inset = .004f;

// Measure the cloth beside the hip in the neutral cut, or only its free folds if their motion is given.
// The figure already accounts for body width.
inline float hemWidth(const std::vector<float>& points, std::span<const float> drape, int body) {
    const auto& arm = body == 2 ? female : male;
    float width = 0;
    for (std::size_t i = 0; i < points.size(); i += 3) {
        const float x = std::abs(points[i]);
        if ((drape.empty() || drape[i + 1] > 0) && points[i + 1] < arm.wrist.y && x < .245f && std::abs(points[i + 2]) < .12f)
            width = std::max(width, x);
    }
    return width;
}

// Height of the lowest edge on the trunk above the pelvis in the neutral cut. Sleeves hang further out.
inline float hemRise(const std::vector<float>& points, int body) {
    float lowest = 1;
    for (std::size_t i = 0; i < points.size(); i += 3)
        if (std::abs(points[i]) < .2f) lowest = std::min(lowest, points[i + 1] - (body == 2 ? female : male).hip);
    return lowest;
}

inline float fade(float a, float b, float v) { return std::clamp((v - a) / (b - a), 0.f, 1.f); }

// A bare armhole of a dress shares its edge with the exposed skin. Sleeves reach at least 10 cm past the joint.
inline std::array<bool, 2> bareArms(const std::vector<float>& points, const Arm& arm) {
    std::array<bool, 2> bare{true, true};
    for (std::size_t i = 0; i < points.size(); i += 3)
        if (points[i + 1] > arm.shoulder.y - .12f && std::abs(points[i]) > arm.shoulder.x + .08f)
            bare[points[i] > 0] = false;
    return bare;
}

// Press the wide shoulder of a sleeved dress under the strap of a vest. The sleeve keeps its cap outside.
inline void strap(Offset& p, const Arm& arm, bool female) {
    const float across = fade(.07f, .09f, p.x) * fade(arm.shoulder.x + .06f, arm.shoulder.x + .02f, p.x);
    const float slope = std::min(std::abs(p.z), .07f);
    const float room = (female ? .074f : .090f) - .30f * std::max(0.f, p.x - .09f) - 11 * slope * slope;
    p.y -= across * std::max(0.f, p.y - arm.shoulder.y - room);
}

// A hood worn over the head rises far above the shoulder. A folded one and every collar end below it.
inline bool hooded(const std::vector<float>& points, const Arm& arm) {
    for (std::size_t i = 1; i < points.size(); i += 3)
        if (points[i] > arm.shoulder.y + .22f) return true;
    return false;
}

// Press the sides of a folded hood onto the slope beside the neck. The collar of a jacket stands just above it.
// Plain shirts already lie below this line.
inline void foldHood(Offset& p, const Arm& arm, bool female) {
    const float across = fade(.090f, .105f, p.x) * fade(.185f, .155f, p.x);
    const float back = std::clamp(p.z, 0.f, .09f);
    const float room = (female ? .079f : .093f) - .25f * (p.x - .11f) - 9 * back * back;
    p.y -= across * std::max(0.f, p.y - arm.shoulder.y - room);
}

// The front rests on the fitted bra or swim top. Fade the underarm and waist folds
// out before they can pull that panel behind its stationary underlayer.
inline float chestSupport(const Offset& p, const Arm& arm) {
    const float down = arm.shoulder.y - p.y;
    const float panel = fade(arm.chest + .020f, arm.chest, p.x);
    return panel * fade(-.042f, -.072f, p.z) * fade(-.024f, .039f, down) * fade(.225f, .185f, down);
}

// Keep front detail in the opening. Take in the upper chest gradually, then turn
// the raised collar more sharply under the lapels.
inline void lapels(Offset& p, float down, float blend) {
    const float panel = fade(.025f, .058f, p.x) * blend;
    const float chest = fade(.25f, .17f, down);
    const float neck = .020f * fade(.110f, .036f, down) + .040f * fade(.039f, -.024f, down);
    const float depth = .157f + .031f * chest - neck - 2.4f * p.x * p.x;
    p.z += panel * std::max(0.f, -p.z - depth);
}

// Hold the loose back of a shirt between the shoulder blades and the lining of the closest jackets.
// The room narrows at the nape, widens beside the spine and slopes towards the armhole of a vest.
// The inset keeps the skin below its shirt.
inline void yoke(Offset& p, float down, float shoulder, bool female, float inset) {
    const float across = fade(shoulder + .070f, shoulder + .010f, p.x);
    const float blend = across * fade(-.090f, -.050f, down) * fade(.215f, .165f, down);
    const float spine = female ? .065f - .018f * fade(.070f, .130f, down) : .066f + .016f * fade(0, .090f, down);
    const float blade = .010f * fade(.020f, .060f, p.x) * fade(-.010f, .030f, down);
    const float slope = .45f * std::max(0.f, p.x - (shoulder - .062f));
    p.z -= blend * std::max(0.f, p.z - (spine + blade - slope - inset));
}

// Fit excess cloth to the rib, waist and hip sections of each adult block, in metres.
// Keep a close-fitting bodice at its natural width. Leave room for dress folds in a stride.
// The inset keeps the skin below its shirt.
inline void waist(Offset& p, float down, float blend, bool female, bool dress, float inset) {
    const float ribs = female ? fade(.225f, .135f, down) : fade(.285f, .150f, down);
    const float hips = female ? fade(.234f, .435f, down) : fade(.310f, .455f, down);
    const float width = (female ? .123f + .055f * hips : .142f + .024f * hips) + .027f * ribs - inset;
    const float back = female ? .032f + .023f * ribs + .074f * fade(.28f, .43f, down)
                              : .069f + .017f * ribs + .035f * fade(.335f, .420f, down);
    const float centre = female ? -.052f + .027f * hips : -.033f + .01f * hips;
    const float x = p.x / (dress ? .925f * width : width);
    const float z = (p.z - centre) / (p.z > centre ? back - inset - centre : centre + .159f - inset);
    const float radius = std::sqrt(x * x + z * z);
    if (radius > 1) {
        const float amount = blend * fade(.125f, .175f, down) * fade(.027f, .070f, p.x);
        const float side = std::max(amount, blend * fade(.1f, .165f, down) * fade(-.045f, .020f, p.z));
        p = p - Offset{p.x, 0, p.z - centre} * (side * (1 - 1 / radius));
    }
}

// Limit the pull on a sleeve beyond the jacket cuff, where the bare arm inside it keeps its full girth.
// The length runs from the shoulder at 0 over the elbow at 1 to the wrist at 2.
inline float sleevePull(float pull, float radius, float length, float cuff) {
    const float girth = std::min(.060f, .078f - .022f * length);
    const float spare = std::max(0.f, 1 - girth / std::max(radius, girth));
    return std::min(pull, std::lerp(1.f, spare, fade(cuff - .06f, cuff - .02f, length)));
}

// Gather the wide sleeve of a robe until it fits into a jacket sleeve. The skirt starts further down.
inline float gather(const Offset& p, float radius, const Arm& arm) {
    constexpr float room = .038f;
    return radius > room ? (1 - room / radius) * fade(arm.shoulder.x + .06f, arm.shoulder.x + .10f, p.x) *
                               fade(arm.hip, arm.hip + .05f, p.y) : 0;
}
} // namespace shirt

// Keep the skin of a shirt inside the trunk that tuckShirt presses below a sleeved jacket. Arms, neckline and hem stay.
inline void tuckSkin(std::vector<float>& positions, int body) {
    using shirt::fade;
    const auto& arm = body == 2 ? shirt::female : shirt::male;
    for (std::size_t i = 0; i + 2 < positions.size(); i += 3) {
        Offset p{std::abs(positions[i]), positions[i + 1], positions[i + 2]};
        const float down = arm.shoulder.y - p.y;
        if (p.x >= .245f || down <= -.10f || down >= .56f) continue;
        const float trunk = fade(.245f, .180f, p.x) * fade(.56f, .47f, down);
        shirt::yoke(p, down, arm.shoulder.x, body == 2, shirt::inset);
        if (down > .125f) shirt::waist(p, down, trunk, body == 2, false, shirt::inset);
        positions[i] = std::copysign(p.x, positions[i]);
        positions[i + 2] = p.z;
    }
}

// Ease a loose sleeve towards the two arm bones in the neutral bind pose. The jacket and
// the shirt then receive the same body morphs and skeletal pose, including at the elbow.
// On a separate cuff, anchor only the portion covered by the sleeve.
inline void tuckShirt(std::vector<float>& positions, int body, const ShirtFit& fit, std::span<float> fall = {}) {
    const float sleeve = fit.sleeve;
    // Swim tops and bras share a cut edge with exposed skin. Moving that edge opens a hole.
    if (sleeve == 0 || fit.fitted) return;
    if (fit.skin && sleeve > 0) return tuckSkin(positions, body);
    const auto& arm = body == 2 ? shirt::female : shirt::male;
    using shirt::fade;
    auto dot = [](Offset a, Offset b) { return a.x * b.x + a.y * b.y + a.z * b.z; };
    const auto pinned = fit.dress && sleeve < 0 ? shirt::bareArms(positions, arm) : std::array<bool, 2>{};
    const float inset = fit.skin ? shirt::inset : 0;
    const bool folded = fit.shirt && sleeve > 0 && !shirt::hooded(positions, arm);
    for (std::size_t i = 0; i + 2 < positions.size(); i += 3) {
        Offset p{std::abs(positions[i]), positions[i + 1], positions[i + 2]};
        const float support = fit.shirt ? shirt::chestSupport(p, arm) : 0;
        if (fit.dress && p.y < arm.hip - .045f) continue;
        const bool bare = pinned[positions[i] > 0];
        if (fit.dress && sleeve < 0 && !bare) shirt::strap(p, arm, body == 2);
        if (fit.dress && sleeve > 0 && p.y > arm.shoulder.y - .035f && p.x > .09f) {
            const float fan = fade(-.035f, .022f, p.y - arm.shoulder.y) * fade(.09f, .126f, p.x);
            p = p + (arm.shoulder - p) * (.93f * fan);
        }
        if (fit.shirt) {
            const float ridge = fade(.067f, .103f, p.x) * fade(.028f, .076f, p.y - arm.shoulder.y);
            p.y -= .008f * ridge;
            if (folded) shirt::foldHood(p, arm, body == 2);
            if (!fit.cropped) p.y += .016f * fade(.08f, .12f, p.x) * fade(arm.hip + .085f, arm.hip + .040f, p.y);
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
            const float cover = fade(sleeve + .10f, sleeve - .025f, length);
            const float blend = fade(fit.dress ? .027f : .018f, .010f, dot(radius, radius)) *
                                fade(arm.shoulder.x - .03f, arm.shoulder.x + .035f, p.x) * cover;
            const float loose = fit.dress ? shirt::gather(p, std::sqrt(dot(radius, radius)), arm) * cover : 0;
            const float pull = std::max((fit.dress ? .73f : .58f) * blend, loose);
            p = p - radius * shirt::sleevePull(pull, std::sqrt(dot(radius, radius)), length, sleeve);
            if (!fall.empty()) {
                constexpr float centre = 128.f / 255.f;
                fall[i] += (centre - fall[i]) * cover;
                fall[i + 1] *= 1 - cover;
                fall[i + 2] += (centre - fall[i + 2]) * cover;
            }
        }
        if (sleeve > 0) {
            const float nape = std::max(fade(.026f, .073f, p.x), fade(0, .063f, arm.shoulder.y - p.y));
            const float across = fade(.31f, .22f, p.x) * fade(.19f, .35f, p.y - arm.hip) * nape;
            p.z -= .016f * across * fade(-.025f, .045f, p.z);
        }
        // Under a vest only the side of the shirt gives way, not the sleeve that hangs outside.
        const float outside = fit.shirt && sleeve < 0 && p.x > arm.shoulder.x ? .055f : .09f;
        const float underarm = (bare ? 0 : 1 - support) * fade(outside, outside - .072f, std::abs(p.x - arm.shoulder.x)) *
                               fade(.112f, .045f, std::abs(p.y - arm.shoulder.y + .112f));
        p.z -= .32f * underarm * (p.z - arm.shoulder.z);
        p.y += .014f * underarm;
        p.x -= .037f * underarm;
        if (fit.shirt && !fit.skin && sleeve < 0) {
            // The creased sleeve keeps its distance to the bare arm inside it.
            const float upper = fade(0, dot(arm.elbow - arm.shoulder, arm.elbow - arm.shoulder),
                                     dot(p - arm.shoulder, arm.elbow - arm.shoulder));
            const Offset radius = p - (arm.shoulder + (arm.elbow - arm.shoulder) * upper);
            p = p + radius * (.14f * underarm * fade(0, .03f, p.x - arm.shoulder.x + .037f * underarm));
        }
        const float down = arm.shoulder.y - p.y;
        if (p.x < .245f && down > -.10f && down < .56f) {
            const float release = fit.dress ? fade(-.045f, .012f, p.y - arm.hip) : fade(.56f, .47f, down);
            const float trunk = fade(.245f, .180f, p.x) * release;
            if (fit.shirt || fit.dress) {
                shirt::lapels(p, down, trunk);
                shirt::yoke(p, down, arm.shoulder.x, body == 2, inset);
            }
            if (down > .125f) shirt::waist(p, down, trunk * (1 - support), body == 2, fit.dress, inset);
        }
        positions[i] = std::copysign(p.x, positions[i]);
        positions[i + 1] = p.y;
        positions[i + 2] = p.z;
    }
}
} // namespace rpc
