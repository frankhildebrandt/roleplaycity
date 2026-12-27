#include "geometry.hpp"

#include <algorithm>
#include <array>
#include <cmath>
#include <stdexcept>

namespace rpc {
namespace {
struct Leaf {
    Vector3 point, normal;
    Color colour;
};

// The game assigns a distinct key to every species, silhouette and detail level.
thread_local std::array<std::vector<Leaf>, 253> forms;

Vector3 rotate(Vector3 point, float s, float c) {
    return {c * point.x + s * point.z, point.y, c * point.z - s * point.x};
}
} // namespace

void Geometry::clearPlants() {
    for (auto& form : forms) form.clear();
}

// Use one Lua call instead of replaying every triangle of a familiar plant.
bool Geometry::plant(Vector3 base, float height, float flexibility, int key, float yaw) {
    if (root.height || key < 0 || static_cast<std::size_t>(key) >= forms.size() ||
        !(height > 0) || !(flexibility >= 0))
        throw std::invalid_argument("Invalid plant root or prototype");
    root = {base, height, flexibility, std::sin(yaw), std::cos(yaw), vertices.size(), key};
    const auto& form = forms[key];
    if (form.empty()) return false;
    const auto count = root.first + form.size();
    vertices.resize(count);
    normals.resize(count);
    colors.resize(count);
    auto i = root.first;
    for (const auto& v : form) {
        vertices[i] = base + rotate(v.point, root.sine, root.cosine) * height;
        normals[i] = rotate(v.normal, root.sine, root.cosine);
        colors[i++] = v.colour;
    }
    return true;
}

// The root and maximum horizontal displacement are static. Only the shader samples time.
void Geometry::still() {
    if (!root.height) throw std::logic_error("Missing plant root");
    auto& form = forms[root.key];
    const bool save = root.key && form.empty();
    if (save) form.reserve(vertices.size() - root.first);
    uv.resize(vertices.size());
    secondary.resize(vertices.size());
    const float limit = 0.028f * root.height * root.flexibility;
    sway = std::max(sway, limit);
    for (auto i = root.first; i < vertices.size(); ++i) {
        const auto local = (vertices[i] - root.base) / root.height;
        if (save) {
            form.push_back({rotate(local, -root.sine, root.cosine),
                            rotate(normals[i], -root.sine, root.cosine), colors[i]});
        }
        const float h = std::clamp(local.y, 0.0f, 1.0f);
        uv[i] = {root.base.x, root.base.z};
        secondary[i] = {limit * h * h, -4.0f};
    }
    root = {};
}
} // namespace rpc
