#include "rig.hpp"
#include "ink_mesh.hpp"
#include <raymath.h>
#include <array>
#include <cmath>
#include <limits>

namespace rpc {
// The picker sees the same morphed positions, bone weights and camera as the last studio frame.
Vector3 SkinMesh::Picking::place(int i, const Matrix* matrices) const {
    const auto* p = &positions[3 * i];
    Vector3 point{};
    for (int j = 0; j < 4; ++j) {
        const float weight = weights[4 * i + j];
        if (weight == 0) continue;
        point += Vector3Transform({p[0], p[1], p[2]}, matrices[int(joints[4 * i + j])]) * weight;
    }
    return point;
}

std::tuple<float, int, int, int> SkinMesh::pick(Pose& pose, float x, float y, float z, float dx, float dy,
                                                float dz, float limit, bool skin) const {
    if (!pickData) return {limit, -1, 0, 0};
    const auto& data = *pickData;
    const auto world = pose.carry(data.positions, data.joints, data.weights);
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

// The inverse of pick: follow a stored anchor to the posed skin. Only its own triangle needs skinning.
std::tuple<bool, float, float, float, float, float, float> SkinMesh::locate(Pose& pose, int face, int u,
                                                                            int v) const {
    constexpr std::tuple missing{false, 0.f, 0.f, 0.f, 0.f, 0.f, 0.f};
    if (!pickData || face < 0) return missing;
    const auto& data = *pickData;
    const auto& map = tattoos::surface(data.body);
    const bool joined = data.part == tattoos::surfaces;
    const int first = joined ? map.starts[1] : map.starts[data.part];
    const int end = joined ? map.starts.back() : map.starts[data.part + 1];
    if (face < first || face >= end) return missing;
    const auto [i, j, k] = map.faces[face].corners;
    const float s = u / 4095.f, t = v / 4095.f;
    const auto target = map.points[i].uv * (1 - s - t) + map.points[j].uv * s + map.points[k].uv * t;
    auto uv = [&](int n) { return Vector2{data.uv[2 * n], data.uv[2 * n + 1]}; };
    // Folded texture triangles can share an address. The closest one in the bind pose is meant.
    const auto bind = map.points[i].position * (1 - s - t) + map.points[j].position * s + map.points[k].position * t;
    auto rest = [&](int n) { return Vector3{data.positions[3 * n], data.positions[3 * n + 1], data.positions[3 * n + 2]}; };
    float nearest = std::numeric_limits<float>::max(), p = 0, q = 0;
    std::array<int, 3> found{-1, -1, -1};
    auto cross = [](Vector2 a, Vector2 b) { return a.x * b.y - a.y * b.x; };
    for (size_t n = 0; n < data.indices.size(); n += 3) {
        const int a = data.indices[n], b = data.indices[n + 1], c = data.indices[n + 2];
        const auto e = uv(b) - uv(a), f = uv(c) - uv(a), offset = target - uv(a);
        const float det = cross(e, f);
        if (std::abs(det) < 1e-12f) continue;
        const float x = cross(offset, f) / det, y = cross(e, offset) / det;
        if (x < -0.0005f || y < -0.0005f || x + y > 1.0005f) continue;
        const float distance = Vector3Distance(rest(a) * (1 - x - y) + rest(b) * x + rest(c) * y, bind);
        if (distance >= nearest) continue;
        nearest = distance;
        found = {a, b, c};
        p = x;
        q = y;
    }
    if (found[0] < 0) return missing;
    const auto* matrices = pose.transforms().data();
    const auto origin = data.place(found[0], matrices);
    const auto du = data.place(found[1], matrices) - origin, dv = data.place(found[2], matrices) - origin;
    const auto point = origin + du * p + dv * q;
    const auto normal = Vector3Normalize(Vector3CrossProduct(du, dv));
    return {true, point.x, point.y, point.z, normal.x, normal.y, normal.z};
}
} // namespace rpc
