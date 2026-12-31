#include "geometry.hpp"
#include "world/shared.hpp"

#include <raymath.h>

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

// Round the light over the crown once per prototype. Bark, stems and rocks retain their own normals.
Vector3 canopy(Vector3 normal, Vector3 local, unsigned char material) {
    constexpr unsigned char leaves = 0x2c, needles = 0x2d;
    if (material != leaves && material != needles) return normal;
    const auto radial = Vector3Normalize({local.x, (local.y - 0.6f) * 0.62f, local.z});
    return Vector3Normalize(normal * 0.46f + radial);
}

// Keep the Lua generator's double precision until the final vertex conversion.
Vector3 point(double x, double y, double z) {
    return {static_cast<float>(x), static_cast<float>(y), static_cast<float>(z)};
}

// The second texture coordinate of a plant. Shrubs, ferns and flowers add their height above the root, so whoever
// brushes past can push them aside. Trees stand firm. Must match giving() in shaders/world.vs.
float foliageMark(float height, float above) {
    constexpr float tallestShrub = 2.4f, perMetre = 0.3f;
    return height > tallestShrub ? foliage : foliage - perMetre * std::clamp(above, 0.0f, tallestShrub);
}
} // namespace

void Geometry::clearPlants() {
    for (auto& form : forms) form.clear();
}

void Geometry::clearPlant(int key) {
    forms.at(static_cast<std::size_t>(key)).clear();
}

// Whether this thread already holds the shared model with this key.
bool Geometry::planted(int key) {
    return !forms.at(static_cast<std::size_t>(key)).empty();
}

// Bend the blades of a whole clump in one call. Lua chooses its roots, dimensions and palette.
void Geometry::grass(double x, double y, double z, double seed, double size, int count,
                     uint32_t first, uint32_t second, uint32_t third, uint32_t fourth) {
    const uint32_t colors[]{first, second, third, fourth};
    if (count < 1 || count > 16) throw std::invalid_argument("Invalid grass blade count");
    for (int i = 0; i < count; ++i) {
        const double a = seed * 31 + i * 2.4;
        const double u = std::cos(a), v = std::sin(a);
        const double span = size * (0.18 + i * 0.069);
        const double h = size * (1 - i * (0.051 + 0.022 * std::sin(a * 5)));
        const double w = size * (count < 6 ? 0.095 : 0.06) * (1 + 0.22 * v);
        const auto base = point(x + span * 0.27 * u, y - 0.09, z + span * 0.27 * v);
        const double mx = x + span * 0.53 * u, my = y + h * 0.61, mz = z + span * 0.53 * v;
        const auto tip = point(x + span * u, y + h, z + span * v);
        triangle(base, point(mx - v * w, my, mz + u * w), tip, colors[i % 3]);
        triangle(base, tip, point(mx + v * w, my, mz - u * w), colors[i % 3 + 1]);
    }
}

// Sweep paired leaflets over a curved spine and taper each frond towards its tip.
void Geometry::fern(double x, double y, double z, double seed, double height,
                    uint32_t first, uint32_t second, uint32_t third, uint32_t fourth) {
    const uint32_t colors[]{first, second, third, fourth};
    for (int i = 0; i < 6; ++i) {
        const double a = seed * 53 + i * 2.4;
        const double u = std::cos(a) * height * 1.42, v = std::sin(a) * height * 1.42;
        const double lift = height * (1 - 0.07 * i);
        auto base = point(x, y - 0.06, z);
        for (int j = 1; j <= 6; ++j) {
            const double t = j / 6.0, w = 0.19 - 0.13 * t;
            const double bx = x + u * t, by = y + lift * (3 - 2 * t) * t * 0.9, bz = z + v * t;
            const auto tip = point(bx, by, bz);
            triangle(base, point(bx - v * w, by - height * 0.09, bz + u * w), tip, colors[j % 3]);
            triangle(base, tip, point(bx + v * w, by - height * 0.09, bz - u * w), colors[j % 3 + 1]);
            base = tip;
        }
    }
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

// A picture of a plant on two triangles. The shader turns them around the root, so they carry the shape instead of a
// normal: height, heading and the layer of the picture. Their colour holds the crown for the shadow: how far it reaches
// and where it is widest, both in heights of the tree.
void Geometry::card(Vector3 root, float height, float yaw, int layer, float reach, float middle) {
    if (!(height > 0) || layer < 0) throw std::invalid_argument("Invalid card");
    uv.resize(vertices.size());
    auto crown = ColorFromNormalized({reach, middle, 1, 1});
    crown.a = 0x2f;
    for (Vector2 corner : {Vector2{0, 0}, {1, 0}, {1, 1}, {0, 0}, {1, 1}, {0, 1}}) {
        vertices.push_back({root.x, root.y + corner.y * height, root.z});
        normals.push_back({height, yaw, float(layer)});
        colors.push_back(crown);
        uv.push_back(corner);
    }
    secondary.resize(vertices.size());
    sway = std::max(sway, 0.4f * height);
}

// The root and maximum horizontal displacement are static. Only the shader samples time.
void Geometry::still() {
    if (!root.height) throw std::logic_error("Missing plant root");
    auto& form = forms[root.key];
    const bool save = root.key && form.empty();
    if (save && journal) world::shared::keep(root.key, root.first ? nullptr : journal.get());
    if (save) form.reserve(vertices.size() - root.first);
    uv.resize(vertices.size());
    secondary.resize(vertices.size());
    const float limit = 0.028f * root.height * root.flexibility;
    sway = std::max(sway, limit);
    for (auto i = root.first; i < vertices.size(); ++i) {
        const auto local = (vertices[i] - root.base) / root.height;
        if (save) {
            normals[i] = canopy(normals[i], local, colors[i].a);
            form.push_back({rotate(local, -root.sine, root.cosine),
                            rotate(normals[i], -root.sine, root.cosine), colors[i]});
        }
        const float h = std::clamp(local.y, 0.0f, 1.0f);
        uv[i] = {root.base.x, root.base.z};
        secondary[i] = {limit * h * h, foliageMark(root.height, vertices[i].y - root.base.y)};
    }
    root = {};
}
} // namespace rpc
