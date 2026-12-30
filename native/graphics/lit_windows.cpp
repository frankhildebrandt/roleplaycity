#include "lit_windows.hpp"

#include <algorithm>
#include <cmath>
#include <utility>

namespace rpc {
namespace {
// The tags of shaders/world.vs for a pane with a light and for the two halves of one with a furnished room. Framed panes
// have their own.
bool framed(Color color) { return color.a == 0x0b || color.a == 0x0d; }
bool lit(Color color) { return color.a == 0x16 || color.a == 0x1a || color.a == 0x1c || framed(color); }
bool glazed(Color color) { return color.a == 0x3e; }
bool shines(Color color) { return lit(color) || glazed(color); }

// The width of a painted frame, see shaders/casing.glsl.
constexpr float casing = 0.11f;

// Slits and skylights stay dark.
constexpr float smallest = 0.5f;

// The other face of the same thin pane.
bool known(const std::vector<LitWindow>& found, const LitWindow& window) {
    return std::any_of(found.begin(), found.end(), [&](const LitWindow& other) {
        return other.clear() && Vector3Distance(other.center, window.center) < 0.05f;
    });
}

float roomNumber(Vector3 cell) { return 432 * cell.x + 137 * cell.y + 581 * cell.z; }
} // namespace

bool LitWindow::clear() const { return std::abs(tint.w - 0x3e / 255.0f) < 0.001f; }

LitWindow LitWindow::placed(const Matrix& model, Vector3 origin) const {
    const Vector3 place{model.m12 + origin.x, model.m13 + origin.y, model.m14 + origin.z};
    auto result = *this;
    result.center = Vector3Transform(center, model);
    result.facing = {model.m0 * facing.x + model.m8 * facing.y, model.m2 * facing.x + model.m10 * facing.y};
    result.room += roomNumber({std::round(place.x), std::round(place.y), std::round(place.z)});
    result.room -= 1021 * std::floor(result.room / 1021);
    return result;
}

std::vector<LitWindow> litWindows(const std::vector<Vector3>& vertices, const std::vector<Vector3>& normals,
                                  const std::vector<Color>& colors) {
    std::vector<LitWindow> found;
    for (size_t i = 0; i + 5 < vertices.size(); i += 3) {
        const bool pair = shines(colors[i]) && shines(colors[i + 3]) && vertices[i] == vertices[i + 3] &&
                          vertices[i + 2] == vertices[i + 4];
        if (!pair) continue;
        auto across = vertices[i + 1] - vertices[i], up = vertices[i + 2] - vertices[i + 1];
        if (std::abs(across.y) > std::abs(up.y)) std::swap(across, up);
        const float frame = framed(colors[i]) ? casing : 0.0f;
        const Vector2 size{Vector3Length(across) - 2 * frame, Vector3Length(up) - 2 * frame};
        const auto corner = vertices[i] + (Vector3Normalize(across) + Vector3Normalize(up)) * frame;
        const Vector3 cell{std::floor(corner.x + 0.37f), std::floor(corner.y + 0.37f), std::floor(corner.z + 0.37f)};
        const LitWindow window{(vertices[i] + vertices[i + 2]) * 0.5f, roomNumber(cell), {normals[i].x, normals[i].z}, size,
                               ColorNormalize(colors[i])};
        if (std::abs(normals[i].y) < 0.1f && size.x * size.y > smallest && !(window.clear() && known(found, window)))
            found.push_back(window);
        i += 3;
    }
    return found;
}
} // namespace rpc
