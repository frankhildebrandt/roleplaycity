#pragma once

#include <raymath.h>

#include <algorithm>
#include <array>
#include <cmath>
#include <optional>
#include <vector>

namespace rpc {
// The direction of a lamp that shines only one way.
struct Cone {
    Vector3 axis;
    float slope;            // half the width at a distance of one
    float lift = 1e9f;      // slope of the line above which a dipped headlight stays dark
    float twin = 0;         // half the distance between two headlights that count as one lamp
    float stop = 1e9f;      // metres to the first wall, for lamps without a shadow
    bool faint = false;     // too weak for a depth picture and for eyes to adapt to its colour

    // Every point of the light lies in this sphere around a point on the axis.
    float middle(float range) const { return range * std::sqrt(1 + slope * slope) / 2; }
};

// Gives the nearest cones of a frame a depth picture of their own. They move, so each frame starts anew.
class Spots {
  public:
    static constexpr int limit = 24, side = 2, pictures = side * side, layer = 6;
    static constexpr float nearClip = 0.3f;

    // Mirrors the structure in shaders/lamp_block.glsl.
    struct Entry {
        Vector3 axis;
        float stop, slope, lift, twin;
        float picture;      // place in the atlas
        float shade;        // strength of the shadow
        float range;
        Vector2 right;      // level direction to the right of the axis, x and z
    };
    static_assert(sizeof(Entry) == 48);

    struct Caster {
        Vector3 position;
        float range;
        Cone cone;
    };

    void enable(bool value) { enabled = value; }
    void clear() { casters.clear(); }
    int count() const { return int(casters.size()); }
    bool full() const { return casters.size() == limit; }

    // Add cones from near to far. A shadow fades before the lamp gives its place to a nearer one.
    Entry add(const Caster& caster, Vector3 viewer, float next) {
        const int index = count();
        casters.push_back(caster);
        const float away = distance(caster, viewer);
        const bool drawn = enabled && !caster.cone.faint && index < pictures;
        const float shade = drawn ? std::clamp((std::min(next, farthest) - away) / 4, 0.0f, 1.0f) : 0;
        shades[index] = shade;
        const auto& cone = caster.cone;
        const auto right = Vector2Normalize({-cone.axis.z, cone.axis.x});
        return {cone.axis, cone.stop, cone.slope, cone.lift, cone.twin, float(index), shade, caster.range, right};
    }

    // From the lit part of the world, not from the lamp itself.
    static float distance(const Caster& caster, Vector3 viewer) {
        return Vector3Distance(caster.position + caster.cone.axis * (0.3f * caster.range), viewer);
    }

    // The next caster whose picture counts, starting at a place in the atlas.
    std::optional<int> next(int place) const {
        for (; place < std::min(count(), pictures); ++place)
            if (shades[place] > 0) return place;
        return std::nullopt;
    }
    const Caster& at(int place) const { return casters[place]; }

    // Relative to the lamp. The shader looks the shadow up with the same two axes.
    static Matrix clip(const Caster& caster) {
        const double extent = nearClip * caster.cone.slope;
        return MatrixMultiply(MatrixLookAt({}, caster.cone.axis, {0, 1, 0}),
                              MatrixFrustum(-extent, extent, -extent, extent, nearClip, caster.range));
    }

  private:
    static constexpr float farthest = 60;
    std::vector<Caster> casters;
    std::array<float, limit> shades{};
    bool enabled = false;
};
} // namespace rpc
