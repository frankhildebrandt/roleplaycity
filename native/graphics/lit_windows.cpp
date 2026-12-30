#include "lit_windows.hpp"

#include <cmath>

namespace rpc {
namespace {
// The tags of shaders/world.vs for a pane with a light and for the two halves of one with a furnished room.
bool lit(Color color) { return color.a == 0x16 || color.a == 0x1a || color.a == 0x1c; }

// Slits and skylights stay dark.
constexpr float smallest = 0.5f;

float roomNumber(Vector3 cell) { return 432 * cell.x + 137 * cell.y + 581 * cell.z; }
} // namespace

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
        const bool pair = lit(colors[i]) && lit(colors[i + 3]) && vertices[i] == vertices[i + 3] &&
                          vertices[i + 2] == vertices[i + 4];
        if (!pair) continue;
        const auto across = vertices[i + 1] - vertices[i], up = vertices[i + 2] - vertices[i + 1];
        const Vector2 size{Vector3Length(across), Vector3Length(up)};
        const auto corner = vertices[i];
        const Vector3 cell{std::floor(corner.x + 0.37f), std::floor(corner.y + 0.37f), std::floor(corner.z + 0.37f)};
        if (std::abs(normals[i].y) < 0.1f && size.x * size.y > smallest)
            found.push_back({(corner + vertices[i + 2]) * 0.5f, roomNumber(cell), {normals[i].x, normals[i].z}, size,
                             ColorNormalize(colors[i])});
        i += 3;
    }
    return found;
}
} // namespace rpc
