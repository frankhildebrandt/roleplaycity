#pragma once

#include <algorithm>
#include <cmath>
#include <vector>

namespace rpc {
// Sliders from -1 to 1. The opening is the depth of a visible neckline in metres, or zero under closed cloth.
// Only that opening shows the cleavage.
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
};

struct Offset {
    float x{}, y{}, z{};

    Offset operator+(const Offset& o) const { return {x + o.x, y + o.y, z + o.z}; }
    Offset operator-(const Offset& o) const { return {x - o.x, y - o.y, z - o.z}; }
    Offset operator*(float s) const { return {x * s, y * s, z * s}; }
    bool operator==(const Offset&) const = default;
};

// Moves all layers in the same morphed bind space, in metres below the shoulder. Forward is -Z.
// Closed cloth keeps one plain front. A neckline shows two natural forms down to its opening.
class TorsoField {
  public:
    explicit TorsoField(const TorsoShape& shape)
        : frame(shape.body == 2 ? female : male), opening(shape.opening), chest(0.10f * unit(shape.chest)),
          bust(unit(shape.bust)), neckline(std::clamp(shape.neckline, 0.0f, 1.0f)), cleavage(unit(shape.cleavage)),
          left{unit(shape.bustL), unit(shape.liftL)}, right{unit(shape.bustR), unit(shape.liftR)} {}

    bool open() const { return opening > 0 && !still(); }
    bool still() const {
        return chest == 0 && bust == 0 && neckline == 0 && left == Side{} && right == Side{} &&
               (opening == 0 || (frame.rest == 0 && cleavage == 0));
    }

    // The displacement of one point, blended from the natural to the plain front at the end of the neckline.
    Offset at(const Offset& p) const {
        const float h = frame.shoulder - p.y;
        if (h <= 0 || h >= 0.295f || std::abs(p.x) >= frame.width) return {};
        const float cover = opening > 0 ? fade(opening - 0.05f, opening + 0.02f, h) : 1;
        Offset move = ribs(p.x, h, p.z);
        if (cover > 0) move = move + plain(p.x, h, p.z) * cover;
        if (cover < 1) move = move + natural(p.x, h, p.z) * (1 - cover);
        return move;
    }

    // Light reaching a point inside the neckline, from one in the open to zero deep in the fold between both sides.
    float light(const Offset& p) const {
        constexpr float reach = 0.030f;
        const float h = frame.shoulder - p.y;
        if (h <= 0 || h >= opening + 0.01f || std::abs(p.x) >= frame.apex) return 1;
        const float sides = natural(p.x - reach, h, p.z).z + natural(p.x + reach, h, p.z).z;
        const float depth = (natural(p.x, h, p.z).z - 0.5f * sides) / reach;
        return 1 - std::clamp(1.1f * (depth - 0.10f), 0.0f, 1.0f) * fade(opening + 0.01f, opening - 0.01f, h);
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
        float rest, less, more;
    };
    static constexpr Frame male{1.45419f, -0.036f, 0.210f, 0.015f, 0.006f, 0.008f, 0.040f, 0.080f,
                                0.118f,   0.085f,  0.095f, 0.070f, 0,      0.009f, 0.016f};
    static constexpr Frame female{1.35414f, -0.058f, 0.190f, 0.024f, 0.011f, 0.010f, 0.060f, 0.086f,
                                  0.116f,   0.080f,  0.105f, 0.070f, 0.020f, 0.013f, 0.026f};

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
        const float scale = chest * level * flank;
        return {x * scale, 0, 0.16f * (fade(frame.centre - 0.12f, frame.centre + 0.12f, z) - 0.5f) * scale};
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
        return {-0.09f * neckline * x * contour, rise * contour, -projection * contour};
    }

    // Two rounded forms beside the breastbone. A fuller neckline gathers them and narrows the fold between them.
    Offset natural(float x, float h, float z) const {
        const float front = fade(-0.030f, -0.150f, z);
        if (front == 0) return {};
        const float a = std::abs(x), t = fade(-0.02f, 0.02f, x);
        const float height = 0.009f * std::lerp(left.height, right.height, t);
        const float rest = frame.rest + 0.004f * (std::max(bust, 0.0f) + neckline);
        const float travel = (bust < 0 ? frame.less : frame.more) * bust;
        const float size = rest + travel + 0.009f * std::lerp(left.size, right.size, t);
        const float fold = std::max(0.0f, size + cleavage * (0.010f + 0.25f * size));
        const float apex = frame.apex - 0.010f * neckline, level = frame.level - 0.010f * neckline - height;
        const float v = (h - level) / (h < level ? std::min(frame.above, level) : frame.below);
        const float round = 1.35f + 0.6f * fade(0, 0.8f, std::abs(v));
        auto dome = [&](float u) { return front * std::pow(std::max(0.0f, 1 - u * u - v * v), round); };
        const float whole = dome(std::max(0.0f, a - apex) / frame.outer);
        const float form = a < apex ? dome(std::pow(1 - a / apex, 1 + 0.5f * neckline)) : whole;
        const float hollow =
            front * fade(0.025f, 0.100f, h) * fade(0.285f, 0.185f, h) * fade(frame.width, 0.110f, a);
        const float spread = (0.18f * size - 0.012f * neckline) * form;
        return {x < 0 ? -spread : spread, (0.014f * neckline + height) * form * form,
                rest * hollow - size * whole + fold * (whole - form)};
    }

    Frame frame;
    float opening, chest, bust, neckline, cleavage;
    Side left, right;
};

// Move the points and turn their normals with the cofactor matrix of the local change.
inline void fitTorso(std::vector<float>& positions, std::vector<float>& normals, const TorsoShape& shape) {
    const TorsoField field(shape);
    if (field.still() || (shape.body != 1 && shape.body != 2)) return;
    constexpr float step = 0.0005f;
    auto cross = [](const Offset& a, const Offset& b) {
        return Offset{a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x};
    };
    auto write = [](std::vector<float>& data, std::size_t i, const Offset& p) {
        data[i] = p.x;
        data[i + 1] = p.y;
        data[i + 2] = p.z;
    };
    for (std::size_t i = 0; i + 2 < positions.size() && i + 2 < normals.size(); i += 3) {
        const Offset p{positions[i], positions[i + 1], positions[i + 2]}, move = field.at(p);
        auto slope = [&](const Offset& axis) {
            return (field.at(p + axis * step) - field.at(p - axis * step)) * (0.5f / step);
        };
        Offset dx = slope({1, 0, 0}), dy = slope({0, 1, 0}), dz = slope({0, 0, 1});
        if (move == Offset{} && dx == Offset{} && dy == Offset{} && dz == Offset{}) continue;
        dx.x += 1;
        dy.y += 1;
        dz.z += 1;
        const Offset n = cross(dy, dz) * normals[i] + cross(dz, dx) * normals[i + 1] + cross(dx, dy) * normals[i + 2];
        write(positions, i, p + move);
        const float length = std::sqrt(n.x * n.x + n.y * n.y + n.z * n.z);
        if (length > 0) write(normals, i, n * (1 / length));
    }
}
} // namespace rpc
