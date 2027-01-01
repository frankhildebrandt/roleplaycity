#include "girth.hpp"
#include "body_shape.hpp"

#include <raymath.h>

#include <algorithm>
#include <cmath>
#include <stdexcept>

namespace rpc {
namespace {
constexpr int grain = 4;       // steps across a triangle
constexpr float limit = 0.15f; // metres, where the body begins

struct Limb {
    Vector3 origin, axis, side, up;
    float length;
};

// A hanging part may be anywhere, so it never counts. Neither does cloth that follows other bones.
bool follows(const BodyShape& shape, unsigned short point, std::size_t upper, std::size_t lower) {
    if (!shape.loose.empty() && shape.loose[point]) return false;
    float weight = 0;
    for (std::size_t k = 4 * std::size_t{point}; k < 4 * std::size_t{point} + 4; ++k) {
        const auto joint = static_cast<std::size_t>(shape.joints[k]);
        if (joint == upper || joint == lower) weight += shape.weights[k];
    }
    return weight > 0.5f;
}

Vector3 at(const BodyShape& shape, unsigned short point) {
    const auto* p = &shape.positions[3 * std::size_t{point}];
    return {p[0], p[1], p[2]};
}
} // namespace

std::vector<float> girth(const Pose& pose, const std::vector<const SkinMesh*>& worn, const std::string& from,
                         const std::string& to, float start, float stop, int rows, int sides) {
    if (rows < 1 || rows > 64 || sides < 3 || sides > 64 || !(start < stop))
        throw std::invalid_argument("Invalid measure around a limb");
    const auto upper = pose.index(from), lower = pose.index(to);
    const auto line = pose.pivot(lower) - pose.pivot(upper);
    Limb limb{pose.pivot(upper), Vector3Normalize(line), {}, {}, Vector3Length(line)};
    limb.side = Vector3Normalize(Vector3CrossProduct(limb.axis, {0, 0, 1}));
    limb.up = Vector3CrossProduct(limb.axis, limb.side);
    std::vector<float> result(static_cast<std::size_t>(rows * sides), 0.0f);
    const auto measure = [&](Vector3 point) {
        const auto offset = point - limb.origin;
        const float along = (Vector3DotProduct(offset, limb.axis) / limb.length - start) / (stop - start);
        if (along < 0 || along >= 1) return;
        const float x = Vector3DotProduct(offset, limb.side), y = Vector3DotProduct(offset, limb.up);
        const float distance = std::hypot(x, y);
        if (distance > limit) return;
        const float turn = std::atan2(y, x) / (2 * PI) + 1;
        const int side = static_cast<int>(turn * static_cast<float>(sides) + 0.5f) % sides;
        auto& cell = result[static_cast<std::size_t>(static_cast<int>(along * static_cast<float>(rows)) * sides + side)];
        cell = std::max(cell, distance);
    };
    for (const auto* mesh : worn) {
        const auto& shape = mesh->shape();
        if (!shape) throw std::invalid_argument("The mesh did not keep its shape");
        for (std::size_t i = 0; i + 2 < shape->indices.size(); i += 3) {
            const auto* t = &shape->indices[i];
            if (!follows(*shape, t[0], upper, lower) || !follows(*shape, t[1], upper, lower)
                || !follows(*shape, t[2], upper, lower)) continue;
            const auto a = at(*shape, t[0]), b = at(*shape, t[1]) - a, c = at(*shape, t[2]) - a;
            for (int u = 0; u <= grain; ++u)
                for (int v = 0; u + v <= grain; ++v)
                    measure(a + b * (static_cast<float>(u) / grain) + c * (static_cast<float>(v) / grain));
        }
    }
    return result;
}
} // namespace rpc
