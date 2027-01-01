#include "neon.hpp"
#include "color.hpp"

#include <algorithm>
#include <array>
#include <cmath>
#include <map>
#include <optional>
#include <tuple>

namespace rpc {
namespace {
// Tags of shaders/world.glsl for surfaces that glow and for clear panes.
bool glows(Color color) { return color.a == 0x18; }
bool clear(Color color) { return color.a == 0x3e; }

// How bright a glowing surface looks there, spread over all directions.
constexpr float brightness = 5 / (4 * PI);

// The longest piece in metres, and the faintest light that still shows.
constexpr float piece = 0.75f, faintest = 0.0008f;

// The letters of a sign cover about this share of its area.
constexpr float ink = 0.3f;

// Something smaller than twice the first size is no wall, and no triangle smaller than the second one belongs to any.
constexpr float aside = 0.7f, detail = 0.6f;

using Triangle = std::array<Vector3, 3>;

struct Patch {
    std::tuple<int, int, int, int> key;
    Vector3 center;
    float area;
    Color color;
};

float axisOf(Vector3 v, int axis) { return (&v.x)[axis]; }

void divide(const Triangle& t, Color color, std::vector<Patch>& patches) {
    const std::array edges{Vector3Distance(t[0], t[1]), Vector3Distance(t[1], t[2]), Vector3Distance(t[2], t[0])};
    const auto longest = std::max_element(edges.begin(), edges.end()) - edges.begin();
    if (edges[longest] > piece) {
        const auto &a = t[longest], &b = t[(longest + 1) % 3], &c = t[(longest + 2) % 3];
        const auto middle = (a + b) * 0.5f;
        divide({a, middle, c}, color, patches);
        divide({middle, b, c}, color, patches);
        return;
    }
    const auto center = (t[0] + t[1] + t[2]) / 3;
    const auto cell = [](float value) { return int(std::floor(value / piece)); };
    patches.push_back({{ColorToInt(color), cell(center.x), cell(center.y), cell(center.z)}, center,
                       0.5f * Vector3Length(Vector3CrossProduct(t[1] - t[0], t[2] - t[0])), color});
}

// Where a line along an axis through this point meets a triangle, as a distance along the line.
std::optional<float> meets(const Triangle& t, Vector3 from, int axis) {
    const int u = (axis + 1) % 3, v = (axis + 2) % 3;
    const auto side = [&](int i, int j) {
        return (axisOf(t[j], u) - axisOf(t[i], u)) * (axisOf(from, v) - axisOf(t[i], v)) -
               (axisOf(t[j], v) - axisOf(t[i], v)) * (axisOf(from, u) - axisOf(t[i], u));
    };
    const float a = side(1, 2), b = side(2, 0), c = side(0, 1), sum = a + b + c;
    if (sum == 0 || (std::min({a, b, c}) < 0 && std::max({a, b, c}) > 0)) return std::nullopt;
    return (a * axisOf(t[0], axis) + b * axisOf(t[1], axis) + c * axisOf(t[2], axis)) / sum - axisOf(from, axis);
}

// How far a triangle reaches past a box along an axis, below zero when they overlap.
float past(const Triangle& wall, Vector3 low, Vector3 high, int axis) {
    const auto [first, last] =
        std::minmax({axisOf(wall[0], axis), axisOf(wall[1], axis), axisOf(wall[2], axis)});
    return std::max(first - axisOf(high, axis), axisOf(low, axis) - last);
}

// The free way against and along an axis. Most of nine parallel lines have to end at a wall, so nothing small beside the
// light counts as one.
Vector2 clearance(const std::vector<Triangle>& walls, Vector3 center, int axis) {
    const int u = (axis + 1) % 3, v = (axis + 2) % 3;
    std::array<std::array<float, 9>, 2> ways;
    for (auto& way : ways) way.fill(Neon::farthest);
    for (const auto& wall : walls) {
        if (past(wall, center, center, u) > aside || past(wall, center, center, v) > aside) continue;
        for (int i = 0; i < 9; ++i) {
            auto from = center;
            (&from.x)[u] += aside * (i % 3 - 1);
            (&from.x)[v] += aside * (i / 3 - 1);
            const auto way = meets(wall, from, axis);
            if (!way) continue;
            auto& nearest = ways[*way > 0][i];
            nearest = std::min(nearest, std::abs(*way));
        }
    }
    for (auto& way : ways) std::ranges::nth_element(way, way.begin() + 5);
    return {ways[0][5], ways[1][5]};
}

// Triangles that one of these lines can meet when it starts from somewhere in the box.
std::vector<Triangle> around(const std::vector<Triangle>& walls, Vector3 low, Vector3 high) {
    std::vector<Triangle> near;
    for (const auto& wall : walls) {
        int beside = 0;
        for (int axis = 0; axis < 3 && beside < 2; ++axis) {
            const float away = past(wall, low, high, axis);
            beside += away > Neon::farthest ? 2 : away > aside;
        }
        if (beside < 2) near.push_back(wall);
    }
    return near;
}

// Narrow the walls of a mesh down in two steps, because many pieces usually hang close together.
class Walls {
  public:
    Walls(const std::vector<Vector3>& vertices, const std::vector<Color>& colors) {
        for (size_t i = 0; i + 2 < vertices.size(); i += 3) {
            const auto &a = vertices[i], &b = vertices[i + 1], &c = vertices[i + 2];
            const auto size = Vector3Max(a, Vector3Max(b, c)) - Vector3Min(a, Vector3Min(b, c));
            const bool solid = !glows(colors[i]) && !clear(colors[i]);
            if (solid && std::max({size.x, size.y, size.z}) > detail) all.push_back({a, b, c});
        }
    }

    std::vector<Triangle> beside(Vector3 center) {
        constexpr float block = 5;
        const Vector3 corner{std::floor(center.x / block), std::floor(center.y / block), std::floor(center.z / block)};
        const auto [known, fresh] = blocks.try_emplace({corner.x, corner.y, corner.z});
        if (fresh) known->second = around(all, corner * block, corner * block + Vector3{block, block, block});
        return around(known->second, center, center);
    }

  private:
    std::vector<Triangle> all;
    std::map<std::tuple<float, float, float>, std::vector<Triangle>> blocks;
};

// Merge the patches of one colour that lie in the same cell.
std::vector<Patch> gathered(std::vector<Patch> patches) {
    std::ranges::sort(patches, {}, &Patch::key);
    std::vector<Patch> found;
    for (const auto& patch : patches) {
        if (found.empty() || found.back().key != patch.key) {
            found.push_back(patch);
            continue;
        }
        auto& last = found.back();
        last.area += patch.area;
        last.center = Vector3Lerp(last.center, patch.center, last.area > 0 ? patch.area / last.area : 0);
    }
    return found;
}

std::vector<Neon> search(const std::vector<Vector3>& vertices, const std::vector<Color>& colors) {
    std::vector<Patch> patches;
    for (size_t i = 0; i + 2 < vertices.size(); i += 3)
        if (glows(colors[i])) divide({vertices[i], vertices[i + 1], vertices[i + 2]}, colors[i], patches);
    Walls walls(vertices, colors);
    std::vector<Neon> found;
    for (const auto& patch : gathered(std::move(patches))) {
        const auto near = walls.beside(patch.center);
        const auto x = clearance(near, patch.center, 0), z = clearance(near, patch.center, 2);
        found.emplace_back(patch.center, linear(patch.color) * (patch.area * brightness), Vector4{x.x, x.y, z.x, z.y},
                           clearance(near, patch.center, 1));
    }
    return found;
}
} // namespace

Neon::Neon(Vector3 center, Vector3 light, Vector4 sides, Vector2 levels, Vector2 axis)
    : center(center), reach(std::clamp(std::sqrt(std::max({light.x, light.y, light.z}) / faintest), 1.5f, farthest)),
      light(light), sides(sides), levels(levels), axis(axis) {}

Neon Neon::placed(const Matrix& model) const {
    auto result = *this;
    result.center = Vector3Transform(center, model);
    result.axis = Vector2Normalize({model.m0 * axis.x + model.m8 * axis.y, model.m2 * axis.x + model.m10 * axis.y});
    return result;
}

NeonSearch neonLights(std::vector<Vector3> vertices, std::vector<Color> colors) {
    if (std::ranges::none_of(colors, glows)) return {};
    return std::async(std::launch::async, [vertices = std::move(vertices), colors = std::move(colors)] {
        return search(vertices, colors);
    });
}

std::vector<Neon> neonLetters(Vector3 center, float width, float height, float yaw, Color color, float glow) {
    constexpr float far = Neon::farthest;
    const Vector2 level{std::cos(yaw), -std::sin(yaw)};
    const int count = std::max(1, int(std::ceil(width / piece)));
    const auto light = linear(color) * (glow * ink * width * height / count / (4 * PI));
    std::vector<Neon> found;
    for (int i = 0; i < count; ++i) {
        const float along = width * ((i + 0.5f) / count - 0.5f);
        found.emplace_back(center + Vector3{along * level.x, 0, along * level.y}, light, Vector4{far, far, 0.05f, far},
                           Vector2{far, far}, level);
    }
    return found;
}
} // namespace rpc
