#include "lamp_grid.hpp"

#include <algorithm>
#include <cmath>

namespace {
constexpr std::array<float, 2> sizes{4, 16};
constexpr uint8_t none = 255;

int clampCell(float value, int count) {
    return std::clamp(static_cast<int>(std::floor(value)), 0, count - 1);
}

float square(float value) {
    return value * value;
}

// Squared distance from a point to the span of one cell along an axis.
float gap(float point, float low, float size) {
    return square(std::max({low - point, point - low - size, 0.0f}));
}

float strength(const rpc::LampSphere& lamp, Vector3 point) {
    return lamp.power / (1 + 20 * Vector3DistanceSqr(lamp.center, point) / square(lamp.reach));
}
} // namespace

namespace rpc {
LampGrid::LampGrid() : cells(sizes.size() * layers * side * side) {
#ifndef RPC_GPU
    glGenTextures(1, &texture);
    glActiveTexture(GL_TEXTURE0 + lampCellUnit);
    glBindTexture(GL_TEXTURE_3D, texture);
    glTexImage3D(GL_TEXTURE_3D, 0, GL_RGBA32UI, side, side, static_cast<int>(sizes.size()) * layers, 0,
                 GL_RGBA_INTEGER, GL_UNSIGNED_INT, nullptr);
    glTexParameteri(GL_TEXTURE_3D, GL_TEXTURE_MAX_LEVEL, 0);
    glTexParameteri(GL_TEXTURE_3D, GL_TEXTURE_MIN_FILTER, GL_NEAREST);
    glTexParameteri(GL_TEXTURE_3D, GL_TEXTURE_MAG_FILTER, GL_NEAREST);
    glActiveTexture(GL_TEXTURE0);
#endif
    rebuild({}, {});
}

void LampGrid::rebuild(Vector3 viewer, const std::vector<LampSphere>& lamps) {
    for (auto& list : cells)
        list.fill(none);
    for (int level = 0; level < static_cast<int>(sizes.size()); ++level) {
        const float size = sizes[level];
        const auto corner = [&](float value, int count) { return (std::round(value / size) - count / 2) * size; };
        places[level] = {corner(viewer.x, side), corner(viewer.y, layers), corner(viewer.z, side), size};
        for (size_t i = 0; i < lamps.size(); ++i)
            insert(level, static_cast<uint8_t>(i), lamps);
    }
#ifndef RPC_GPU
    glActiveTexture(GL_TEXTURE0 + lampCellUnit);
    glBindTexture(GL_TEXTURE_3D, texture);
    glTexSubImage3D(GL_TEXTURE_3D, 0, 0, 0, 0, side, side, static_cast<int>(sizes.size()) * layers,
                    GL_RGBA_INTEGER, GL_UNSIGNED_INT, cells.data());
    glActiveTexture(GL_TEXTURE0);
#endif
}

void LampGrid::insert(int level, uint8_t index, const std::vector<LampSphere>& lamps) {
    const auto& lamp = lamps[index];
    const auto& grid = places[level];
    const float size = grid.w, reach = lamp.reach;
    const Vector3 at = (lamp.center - Vector3{grid.x, grid.y, grid.z}) / size;
    const float r = reach / size;
    if (at.x + r < 0 || at.y + r < 0 || at.z + r < 0 || at.x - r > side || at.y - r > layers || at.z - r > side)
        return;
    for (int y = clampCell(at.y - r, layers); y <= clampCell(at.y + r, layers); ++y) {
        const float dy = gap(at.y, static_cast<float>(y), 1);
        for (int z = clampCell(at.z - r, side); z <= clampCell(at.z + r, side); ++z) {
            const float dz = gap(at.z, static_cast<float>(z), 1);
            for (int x = clampCell(at.x - r, side); x <= clampCell(at.x + r, side); ++x) {
                if (dy + dz + gap(at.x, static_cast<float>(x), 1) > r * r) continue;
                const Vector3 center{grid.x + (x + 0.5f) * size, grid.y + (y + 0.5f) * size,
                                     grid.z + (z + 0.5f) * size};
                put(cells[((level * layers + y) * side + z) * side + x], index, center, lamps);
            }
        }
    }
}

// A full list drops the lamp that adds the least light to its cell.
void LampGrid::put(List& list, uint8_t index, Vector3 center, const std::vector<LampSphere>& lamps) {
    if (const auto free = std::find(list.begin(), list.end(), none); free != list.end()) {
        *free = index;
        return;
    }
    const auto weakest = std::min_element(list.begin(), list.end(), [&](uint8_t a, uint8_t b) {
        return strength(lamps[a], center) < strength(lamps[b], center);
    });
    if (strength(lamps[*weakest], center) < strength(lamps[index], center)) *weakest = index;
}
} // namespace rpc
