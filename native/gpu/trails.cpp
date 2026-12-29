#include "trails.hpp"

#include <raymath.h>

#include <utility>

namespace rpc::gpu {
namespace {
// Nothing in the world gets farther than this within one frame.
constexpr float reach = 3.0f;

template <class Map> void turn(Map& map) {
    std::erase_if(map, [](const auto& entry) { return entry.second.now.empty(); });
    for (auto& [key, steps] : map) {
        std::swap(steps.now, steps.before);
        steps.now.clear();
    }
}

float distance(const Matrix& a, const Matrix& b) {
    return Vector3DistanceSqr({a.m12, a.m13, a.m14}, {b.m12, b.m13, b.m14});
}
} // namespace

void Trails::advance(Vector3 next) {
    shift = origin - next;
    origin = next;
    turn(meshes);
    turn(figures);
}

Matrix Trails::moved(Matrix model) const {
    model.m12 += shift.x;
    model.m13 += shift.y;
    model.m14 += shift.z;
    return model;
}

// Several cars share the mesh of a wheel. The nearest one of the last frame is the same wheel.
Matrix Trails::follow(const MeshBuffer& mesh, const Matrix& model) {
    auto& steps = meshes[&mesh];
    steps.now.push_back(model);
    auto closest = model;
    float limit = reach * reach;
    for (const auto& step : steps.before) {
        const auto candidate = moved(step);
        const auto gap = distance(candidate, model);
        if (gap >= limit) continue;
        limit = gap;
        closest = candidate;
    }
    return closest;
}

const Trails::Figure& Trails::follow(const Pose& pose, const Palette& palette, const Matrix& model) {
    auto& steps = figures[&pose];
    if (steps.now.empty()) {
        steps.now.push_back({palette, model});
        if (!steps.before.empty()) {
            auto& last = steps.before.front();
            last.model = moved(last.model);
            if (distance(last.model, model) >= reach * reach) steps.before.clear();
        }
    }
    return steps.before.empty() ? steps.now.front() : steps.before.front();
}
} // namespace rpc::gpu
