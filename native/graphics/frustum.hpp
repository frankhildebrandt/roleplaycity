#pragma once

#include <raylib.h>
#include <raymath.h>

#include <algorithm>
#include <array>

namespace rpc {
struct Sphere {
    Vector3 center{};
    float radius = 0;

    bool touches(const Sphere& other) const {
        return Vector3DistanceSqr(center, other.center) < (radius + other.radius) * (radius + other.radius);
    }
    static Sphere around(const BoundingBox& box) {
        return {(box.min + box.max) * 0.5f, Vector3Distance(box.min, box.max) * 0.5f};
    }
};

enum class DepthRange { standard, reversed };

// Side and far planes of a view volume. Casters between the sun and the near plane must stay visible.
class Frustum {
  public:
    Frustum() = default;
    explicit Frustum(const Matrix& clip, DepthRange depth = DepthRange::standard) {
        const Vector4 x{clip.m0, clip.m4, clip.m8, clip.m12}, y{clip.m1, clip.m5, clip.m9, clip.m13};
        const Vector4 z{clip.m2, clip.m6, clip.m10, clip.m14}, w{clip.m3, clip.m7, clip.m11, clip.m15};
        planes = {w + x, w - x, w + y, w - y, depth == DepthRange::reversed ? z : w - z};
        for (auto& p : planes)
            p = p * (1 / Vector3Length({p.x, p.y, p.z}));
    }

    bool contains(const Sphere& sphere) const {
        return std::all_of(planes.begin(), planes.end(), [&](const Vector4& p) {
            return Vector3DotProduct({p.x, p.y, p.z}, sphere.center) + p.w > -sphere.radius;
        });
    }

  private:
    std::array<Vector4, 5> planes{};
};
} // namespace rpc
