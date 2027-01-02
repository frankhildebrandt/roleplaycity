#pragma once

#include "shape_field.hpp"

#include <algorithm>
#include <cmath>
#include <vector>

namespace rpc {
// The original range is -1 to 1. Circumference and volume now extend two more thirds above that.
// The opening is the depth of a visible neckline in metres, or zero under closed cloth.
// Only that opening shows the cleavage. Taut cloth carries the depth of its own edge in metres and spans the middle
// from one side to the other, while the skin below keeps its hollow.
struct TorsoShape {
    int body{};
    float chest{};
    float bust{};
    float neckline{};
    float bustL{};
    float bustR{};
    float liftL{};
    float liftR{};
    float cleavage{};
    float opening{};
    float gather{};
    float sculpted{};
    float taut{};
};

// Moves all layers in the same morphed bind space, in metres below the shoulder. Forward is -Z.
// Closed cloth keeps one plain front. A neckline shows two natural forms down to its opening.
class TorsoField {
  public:
    explicit TorsoField(const TorsoShape& shape)
        : frame(shape.body == 2 ? female : male), opening(shape.opening), chest(range(shape.chest)),
          bust(unit(shape.bust)), rawBust(range(shape.bust)),
          extra(shape.sculpted >= 1.0f ? 0.0f : frame.more * std::max(0.0f, range(shape.bust) - 1)),
          neckline(std::clamp(shape.neckline, 0.0f, 1.0f)), cleavage(unit(shape.cleavage)),
          gather(std::clamp(shape.gather, -1.0f, 2.0f)), sculpted(std::clamp(shape.sculpted, 0.0f, 1.0f)), taut(shape.taut),
          left{unit(shape.bustL), unit(shape.liftL)}, right{unit(shape.bustR), unit(shape.liftR)} {}

    bool open() const { return opening > 0 && !still(); }
    bool still() const {
        if (sculpted >= 1.0f)
            return chest == 0 && gather == 0 && left == Side{} && right == Side{} && (opening == 0 || cleavage == 0);
        return chest == 0 && bust == 0 && neckline == 0 && gather == 0 && left == Side{} && right == Side{} &&
               (opening == 0 || (frame.rest == 0 && cleavage == 0));
    }

    // The displacement of one point, blended from the natural to the plain front at the end of the neckline.
    Offset at(const Offset& p) const {
        const float h = frame.shoulder - p.y;
        if (h <= 0 || h >= 0.295f || std::abs(p.x) >= frame.width) return {};
        const float deepen = 0.006f * std::max(0.0f, gather - 1.0f);
        const float cover = opening > 0 ? fade(opening - 0.05f + deepen, opening + 0.02f + deepen, h) : 1;
        Offset move = ribs(p.x, h, p.z);
        if (sculpted >= 1.0f) {
            // Support and asymmetry travel through every layer. Only the visible fold ends at the neckline.
            return move + sculptedDetail(p.x, h, p.z, 1 - cover);
        }
        if (cover > 0) move = move + plain(p.x, h, p.z) * cover;
        if (cover < 1) move = move + (taut > 0 ? spanned(p.x, h, p.z) : natural(p.x, h, p.z)) * (1 - cover);
        if (extra > 0) move.z -= projection(p.x, h, p.z);
        return move;
    }

    // Light reaching a point inside the neckline, from one in the open to zero deep in the fold between both sides.
    float light(const Offset& p) const {
        if (taut > 0) return 1;
        const float press = std::max(0.0f, gather - 1.0f);
        const float reach = std::lerp(0.030f, 0.015f, press);
        const float limit = opening + 0.01f + 0.006f * press;
        const float h = frame.shoulder - p.y;
        if (h <= 0 || h >= limit || std::abs(p.x) >= frame.apex) return 1;
        const float sides = natural(p.x - reach, h, p.z).z + natural(p.x + reach, h, p.z).z;
        const float depth = (natural(p.x, h, p.z).z - 0.5f * sides) / reach;
        return 1 - std::clamp((1.1f + 0.9f * press) * (depth - std::lerp(0.10f, 0.04f, press)), 0.0f, 1.0f) *
                       fade(limit, limit - 0.02f, h);
    }

  private:
    struct Side {
        float size, height;
        bool operator==(const Side&) const = default;
    };

    // Travel, growth, reach and limit belong to the plain front. The remaining values place one natural form:
    // its apex beside the midline and below the shoulder, its extent, the hollow around it and its travel.
    struct Frame {
        float shoulder, centre, width;
        float travel, growth, reach, limit;
        float apex, level, outer, above, below;
        float rest, less, more, plateau;
    };
    static constexpr Frame male{1.45419f, -0.036f, 0.210f, 0.015f, 0.006f, 0.008f, 0.040f, 0.080f,
                                0.118f,   0.085f,  0.095f, 0.070f, 0,      0.009f, 0.016f, 0.080f};
    static constexpr Frame female{1.35414f, -0.058f, 0.190f, 0.024f, 0.011f, 0.010f, 0.060f, 0.086f,
                                  0.116f,   0.080f,  0.105f, 0.070f, 0.020f, 0.013f, 0.026f, 0.103f};

    static float range(float value) { return std::clamp(value, -1.0f, 5.0f / 3.0f); }
    static float unit(float value) { return std::clamp(value, -1.0f, 1.0f); }

    // Cubic falloff, including reversed intervals.
    static float fade(float start, float end, float value) {
        const float t = std::clamp((value - start) / (end - start), 0.0f, 1.0f);
        return t * t * (3 - 2 * t);
    }

    // Widen the rib cage around its own axis and narrow the influence towards the armholes.
    Offset ribs(float x, float h, float z) const {
        const float level = h < 0.120f ? fade(0.045f, 0.120f, h) : fade(0.295f, 0.17f, h);
        const float taper = std::max(0.0f, 0.150f - h);
        const float flank = fade(frame.width, frame.width - 0.075f, std::abs(x) + 4.5f * taper * taper);
        const float allowance = 0.036f * std::max(0.0f, chest - 1) * fade(0.075f, 0.145f, h);
        const float scale = (0.10f * unit(chest) + allowance) * level * flank;
        return {x * scale, 0, 0.16f * (fade(frame.centre - 0.12f, frame.centre + 0.12f, z) - 0.5f) * scale};
    }

    // Add volume across the whole front without deepening a fold that already reaches its full depth.
    float projection(float x, float h, float z) const {
        const float taper = std::max(0.0f, 0.15f - h);
        const float width = fade(frame.width, frame.plateau, std::abs(x) + 4.5f * taper * taper);
        const float drop = frame.rest > 0 ? 0.008f * (1.0f - 0.8f * neckline) : 0.0f;
        const float peak = std::lerp(0.068f + 0.5f * drop, frame.level + drop, fade(0.030f, frame.apex, std::abs(x)));
        const float height = fade(0, peak, h) * fade(0.295f, 0.150f + drop, h);
        return extra * width * height * fade(-0.030f, -0.145f, z);
    }

    // One continuous front. The adjustment of a single side vanishes at the centre.
    Offset plain(float x, float h, float z) const {
        const float t = (h - 0.135f) / 0.135f, arc = std::max(0.0f, 1 - t * t);
        const float span = std::abs(x) / frame.width, panel = 1 - span * span * span;
        const float contour = arc * arc * panel * panel * fade(-0.030f, -0.150f, z);
        const float depth = bust * (frame.travel + frame.growth * bust);
        const float split = 0.3f * std::max(depth, 0.0f) + 0.002f * neckline;
        const float volume = frame.reach * (1 - std::abs(depth) / frame.limit);
        const float blend = fade(0.035f, 0.190f, std::abs(x));
        const Side& own = x < 0 ? left : right;
        const float rise = 0.016f * neckline + (0.009f - 0.006f * neckline) * own.height * blend;
        const float projection = depth - split + (split + volume * own.size) * blend - rise * t;
        return {(-0.09f * neckline - 0.11f * std::min(gather, 1.6f)) * x * contour, rise * contour,
                -projection * contour};
    }

    // Two rounded forms beside the breastbone. A fuller neckline lifts them; gather pulls them inward,
    // and extreme corset/push-up press (> 1) brings both mounds together along the centre crease.
    Offset natural(float x, float h, float z) const {
        const float front = fade(-0.030f, -0.150f, z);
        if (front == 0) return {};
        const float a = std::abs(x), t = fade(-0.02f, 0.02f, x);
        const float height = 0.009f * std::lerp(left.height, right.height, t);
        const float rest = frame.rest * (1 - sculpted) + 0.004f * (std::max(bust, 0.0f) + neckline);
        const float travel = (bust < 0 ? frame.less : frame.more) * bust;
        const float size = rest + travel + 0.009f * std::lerp(left.size, right.size, t);
        const float press = std::max(0.0f, gather - 1.0f);
        const float rawFold = size + cleavage * (0.010f + 0.25f * size) +
                              std::clamp(gather, 0.0f, 1.0f) * (0.008f + 0.20f * size);
        // Under extreme corset/push-up press, both inner mounds meet forward of the sternum
        // instead of carving a deep gap back to the ribcage.
        const float fold = std::max(0.0f, rawFold) * (1.0f - 0.58f * press);
        const float tear =
            frame.rest > 0 ? std::max(0.0f, bust) * (1.0f - 0.8f * neckline) * fade(0.12f, 0.18f, opening) : 0.0f;
        const float drop = 0.008f * tear + (frame.rest > 0 ? 0.006f * (extra / frame.more) * (1.0f - 0.8f * neckline) *
                                                                 fade(0.12f, 0.18f, opening)
                                                           : 0.0f);
        const float apex = frame.apex - 0.010f * neckline - (gather > 0 ? 0.017f : 0.009f) * std::min(gather, 1.0f) -
                           0.014f * press;
        const float level = frame.level + drop - (0.010f + 0.006f * press) * neckline - height;
        const float below = frame.below + 0.6f * drop;
        const float pinch = std::max(0.0f, 0.006f - std::abs(frame.above - level));
        const float above = std::min(frame.above, level) - pinch * pinch / 0.024f;
        const float v = (h - level) / (h < level ? above : below);
        const float vRound = 1.35f + 0.6f * fade(0, 0.8f, std::abs(v));
        const float blend = std::min(1.0f, std::max(tear, std::abs(gather)));
        const float baseRound = 1.35f + 0.15f * tear * (1.0f - 2.0f * fade(-0.06f, 0.06f, h - level));
        auto dome = [&](float u) {
            const float r2 = u * u + v * v;
            if (r2 >= 1.0f) return 0.0f;
            const float round =
                std::lerp(vRound, std::lerp(baseRound, 2.20f + 0.20f * press, fade(0.05f, 0.95f, r2)), blend);
            return front * std::pow(1.0f - r2, round);
        };
        const float whole = dome(std::max(0.0f, a - apex) / frame.outer);
        const float inner = 1.0f + 0.5f * neckline + 0.45f * std::clamp(gather, 0.0f, 1.0f) + 1.75f * press;
        const float form = a < apex ? dome(std::pow(1 - a / apex, inner)) : whole;
        const float hollow =
            front * fade(0.025f, 0.100f, h) * fade(0.285f, 0.185f, h) * fade(frame.width, 0.110f, a);
        float spread = (0.18f * size - 0.012f * neckline - 0.020f * gather - 0.014f * press) * form;
        if (spread < 0 && a > 0) {
            const float room = (0.72f + 0.06f * press) * a;
            spread = -room * std::tanh(-spread / room);
        }
        return {x < 0 ? -spread : spread, ((0.014f + 0.005f * press) * neckline + height) * form * form,
                rest * hollow - size * whole + fold * (whole - form)};
    }

    // Per-side volume, cohesive lift, spacing and cleavage centred on the sculpted torsoBare bust lobe.
    Offset sculptedDetail(float x, float h, float z, float exposed) const {
        const float front = fade(-0.030f, -0.150f, z);
        if (front == 0) return {};
        const float a = std::abs(x), sideSign = x < 0 ? -1.0f : 1.0f;
        const Side& own = x < 0 ? left : right;
        const float large = std::clamp(bust, 0.0f, 1.0f);
        const float full = std::clamp((rawBust - 1.0f) * 1.5f, 0.0f, 1.0f);
        const float liftMorph = (0.4f + 0.6f * large) * neckline;
        const float apex = 0.066f;
        const float level = 0.114f + 0.032f * large + 0.020f * full - 0.011f * liftMorph;
        const float above = std::min(level, 0.115f + 0.015f * large);
        const float below = 0.082f + 0.030f * large + 0.018f * full;
        const float outer = 0.078f;
        const float v = (h - level) / (h < level ? above : below);
        const float v2 = v * v;
        if (v2 >= 1.0f) return {};
        const float u = (a - apex) / (a < apex ? apex : outer);
        const float r2 = u * u + v2;
        if (r2 >= 1.0f && (cleavage == 0 || a >= apex)) return {};
        const float form = r2 < 1.0f ? front * std::pow(1.0f - r2, 1.5f) : 0.0f;
        // Smooth bell with wide upper reach lifts the breast and upper chest slope together without creasing.
        const float lobe = r2 < 1.0f ? front * std::pow(1.0f - r2, 1.25f) : 0.0f;
        const float g = std::clamp(gather, -1.0f, 1.0f);
        float shift = (a - apex) * 0.12f * own.size * form - 0.015f * g * lobe;
        if (shift < 0 && a > 0) {
            const float room = 0.65f * a;
            shift = -room * std::tanh(-shift / room);
        }
        const float dy = 0.022f * own.height * lobe;
        const float upperFill = std::max(0.0f, -v);
        float dz = -0.016f * own.size * form - 0.006f * std::max(0.0f, own.height) * upperFill * form -
                   0.004f * std::max(0.0f, g) * form;
        if (cleavage != 0 && a < apex) {
            const float inner = front * std::pow(1.0f - v2, 1.6f) * std::pow(1.0f - a / apex, 1.8f);
            dz += 0.010f * cleavage * inner * exposed;
        }
        return {sideSign * shift, dy, dz};
    }

    // Tight cloth rests on both sides and bridges the breastbone. Its edge gives way, the panel below it hardly does.
    Offset spanned(float x, float h, float z) const {
        const Offset close = natural(x, h, z);
        const float reach = frame.apex - 0.010f * neckline;
        if (std::abs(x) >= reach) return close;
        const Offset a = natural(-reach, h, z), b = natural(reach, h, z);
        const Offset chord = a + (b - a) * ((x + reach) / (2 * reach));
        return close + (chord - close) * std::lerp(0.42f, 0.86f, fade(taut, taut + 0.055f, h));
    }

    Frame frame;
    float opening, chest, bust, rawBust, extra, neckline, cleavage, gather, sculpted, taut;
    Side left, right;
};

inline void fitTorso(std::vector<float>& positions, std::vector<float>& normals, const TorsoShape& shape) {
    const TorsoField field(shape);
    if (field.still() || (shape.body != 1 && shape.body != 2)) return;
    fitField(positions, normals, field);
}
} // namespace rpc
