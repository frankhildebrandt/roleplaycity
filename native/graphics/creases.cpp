#include "creases.hpp"
#include "rig.hpp"

#include <raymath.h>

#include <algorithm>
#include <cmath>

namespace rpc {
namespace {
// Both adult rigs share this order of joints.
enum Bone : std::size_t { pelvis = 0, belly = 1, chest = 3, leftArm = 7, leftThigh = 10, rightArm = 15, rightThigh = 18 };

struct Range {
    float first, full;
    float operator()(float angle) const {
        const float t = std::clamp((angle - first) / (full - first), 0.0f, 1.0f);
        return t * t * (3 - 2 * t);
    }
};

// Angles in radians at which folds appear and at which they are complete. Resting limbs stay below the first one.
constexpr Range shoulders{0.55f, 1.75f}, elbows{0.40f, 1.75f}, hips{0.16f, 1.45f}, knees{0.28f, 1.70f};
constexpr Range leaning{0.14f, 0.85f}, turning{0.05f, 0.60f};

Vector3 turned(const Matrix& m, Vector3 v) {
    return {m.m0 * v.x + m.m4 * v.y + m.m8 * v.z, m.m1 * v.x + m.m5 * v.y + m.m9 * v.z,
            m.m2 * v.x + m.m6 * v.y + m.m10 * v.z};
}

Vector3 turnedBack(const Matrix& m, Vector3 v) {
    return {m.m0 * v.x + m.m1 * v.y + m.m2 * v.z, m.m4 * v.x + m.m5 * v.y + m.m6 * v.z,
            m.m8 * v.x + m.m9 * v.y + m.m10 * v.z};
}

Vector4 with(Vector3 v, float w) { return {v.x, v.y, v.z, w}; }

// Point from a limb in line with its neighbour to the side it moves towards.
Vector3 bend(Vector3 straight, Vector3 now, const Range& strength) {
    const float along = Vector3DotProduct(straight, now);
    const auto aside = Vector3Subtract(now, Vector3Scale(straight, along));
    return Vector3Scale(Vector3Normalize(aside), strength(std::acos(std::clamp(along, -1.0f, 1.0f))));
}

class Figure {
  public:
    explicit Figure(Pose& pose) : pose(pose), posed(pose.transforms()) {}

    Vector3 between(std::size_t from, std::size_t to) const {
        return Vector3Normalize(Vector3Subtract(pose.pivot(to), pose.pivot(from)));
    }
    // A direction on one bone as the cloth on another one sees it.
    Vector3 seen(std::size_t from, std::size_t bone, Vector3 direction) const {
        return turnedBack(posed[from], turned(posed[bone], direction));
    }
    Crease crease(std::size_t root, std::size_t bone, Vector3 straight, Vector3 axis, const Range& strength) const {
        const auto now = seen(root, bone, between(bone, bone + 1));
        return {with(pose.pivot(bone), 0), with(Vector3Normalize(axis), 0), with(bend(straight, now, strength), 0)};
    }

  private:
    const Pose& pose;
    const std::array<Matrix, jointLimit>& posed;
};

// Sleeves are cut for an arm that hangs a little away from the body. Folds rise from the crotch to the hip bone.
void addSide(const Figure& figure, std::size_t arm, std::size_t thigh, Crease* out) {
    const auto upper = figure.between(arm, arm + 1), fore = figure.between(arm + 1, arm + 2);
    const auto leg = figure.between(thigh, thigh + 1), calf = figure.between(thigh + 1, thigh + 2);
    const auto outwards = Vector3{leg.x < 0 ? -0.45f : 0.45f, 0, 0};
    out[0] = figure.crease(chest, arm, upper, upper, shoulders);
    out[1] = figure.crease(arm, arm + 1, upper, Vector3Add(upper, fore), elbows);
    out[2] = figure.crease(pelvis, thigh, leg, Vector3Add(leg, outwards), hips);
    out[3] = figure.crease(thigh, thigh + 1, leg, Vector3Add(leg, calf), knees);
}

// Raised thighs push the cloth up against the belly, like leaning forward does.
Crease waist(const Figure& figure, Vector3 pivot, float raised) {
    constexpr Vector3 up{0, 1, 0}, ahead{0, 0, -1};
    auto shorter = bend(up, figure.seen(pelvis, chest, up), leaning);
    shorter.z -= 0.6f * raised;
    const auto facing = figure.seen(pelvis, chest, ahead);
    const float twist = std::atan2(facing.x, -facing.z);
    return {with(pivot, 0), with(up, 0), with(Vector3ClampValue(shorter, 0, 1), std::copysign(turning(std::abs(twist)), twist))};
}
} // namespace

Creases creases(Pose& pose) {
    Creases result{};
    const Figure figure(pose);
    addSide(figure, leftArm, leftThigh, &result[0]);
    addSide(figure, rightArm, rightThigh, &result[4]);
    const float raised = std::min(std::max(-result[2].bend.z, 0.0f), std::max(-result[6].bend.z, 0.0f));
    result[8] = waist(figure, pose.pivot(belly), raised);
    return result;
}
} // namespace rpc
