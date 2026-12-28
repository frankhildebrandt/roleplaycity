#include "rig.hpp"
#include "ink_mesh.hpp"
#include <raymath.h>
#include <cmath>

namespace rpc {
// The picker sees the same morphed positions, bone weights and camera as the last studio frame.
std::tuple<float, int, int, int> SkinMesh::pick(Pose& pose, float x, float y, float z, float dx, float dy,
                                                float dz, float limit, bool skin) const {
    if (!pickData) return {limit, -1, 0, 0};
    const auto& data = *pickData;
    const auto& matrices = pose.transforms();
    std::vector<Vector3> world(data.positions.size() / 3);
    for (size_t i = 0; i < world.size(); ++i) {
        const auto* p = &data.positions[3 * i];
        for (int j = 0; j < 4; ++j) {
            const float weight = data.weights[4 * i + j];
            if (weight == 0) continue;
            const auto& matrix = matrices[int(data.joints[4 * i + j])];
            world[i] += Vector3Transform({p[0], p[1], p[2]}, matrix) * weight;
        }
    }
    Vector2 hit{};
    bool found = false;
    const Vector3 origin{x, y, z}, direction{dx, dy, dz};
    auto uv = [&](int i) { return Vector2{data.uv[2 * i], data.uv[2 * i + 1]}; };
    for (size_t i = 0; i < data.indices.size(); i += 3) {
        const auto a = data.indices[i], b = data.indices[i + 1], c = data.indices[i + 2];
        const auto e = world[b] - world[a], f = world[c] - world[a];
        const auto p = Vector3CrossProduct(direction, f);
        const float det = Vector3DotProduct(e, p);
        if (std::abs(det) < 1e-10f) continue;
        const auto relative = origin - world[a];
        const float u = Vector3DotProduct(relative, p) / det;
        if (u < 0 || u > 1) continue;
        const auto q = Vector3CrossProduct(relative, e);
        const float v = Vector3DotProduct(direction, q) / det;
        if (v < 0 || u + v > 1) continue;
        const float t = Vector3DotProduct(f, q) / det;
        if (t <= 0 || t >= limit) continue;
        limit = t;
        found = true;
        hit = uv(a) * (1 - u - v) + uv(b) * u + uv(c) * v;
    }
    if (!found || !skin) return {limit, -1, 0, 0};
    const auto [index, u, v] = tattoos::surface(data.body).anchor(data.part, hit);
    return {limit, index, u, v};
}
} // namespace rpc
