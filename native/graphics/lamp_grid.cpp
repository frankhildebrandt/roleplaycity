#include "lamp_grid.hpp"

#include <algorithm>
#include <cmath>

namespace {
constexpr std::array<float, 2> sizes{4, 16};
constexpr uint8_t none = 255;
constexpr float hiddenStrength = -1; // gives way to every other lamp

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
// Compare the sphere around a cell with the cone.
bool LampSphere::Beam::lights(Vector3 center, float size) const {
    const auto ray = center - apex;
    const float along = Vector3DotProduct(ray, cone.axis), around = 0.87f * size;
    const float aside = std::sqrt(std::max(0.0f, Vector3LengthSqr(ray) - along * along)) - cone.twin;
    return along > -around && aside - cone.slope * along < around * std::sqrt(1 + cone.slope * cone.slope);
}

bool Slab::meets(const LampSphere& lamp) const {
    const auto& [x, y, z] = lamp.center;
    const auto stops = [&](float gap) { return gap >= lamp.shadowFrom && gap < lamp.reach; };
    return (stops(bottom - y) || stops(y - top)) && x + lamp.reach > area.left && x - lamp.reach < area.right &&
           z + lamp.reach > area.back && z - lamp.reach < area.front;
}

// Follow the light through the outline of the cell to the face of the slab that it meets first.
bool Slab::hides(const LampSphere& lamp, Vector3 center, float size) const {
    const auto& from = lamp.center;
    const float low = center.y - size / 2, high = center.y + size / 2;
    const bool rising = bottom - from.y >= lamp.shadowFrom && low >= bottom;
    const bool falling = from.y - top >= lamp.shadowFrom && high <= top;
    if (!rising && !falling) return false;
    const float way = (rising ? bottom : top) - from.y;
    const float near = way / ((rising ? low : high) - from.y), far = way / ((rising ? high : low) - from.y);
    const auto span = [&](float lampAt, float middle) {
        const float a = middle - size / 2 - lampAt, b = middle + size / 2 - lampAt;
        return std::pair{lampAt + std::min(a * near, a * far), lampAt + std::max(b * near, b * far)};
    };
    const auto [left, right] = span(from.x, center.x);
    const auto [back, front] = span(from.z, center.z);
    if (left < area.left || right > area.right || back < area.back || front > area.front) return false;
    return std::none_of(openings.begin(), openings.end(), [&](const Area& open) {
        return right > open.left && left < open.right && front > open.back && back < open.front;
    });
}

LampGrid::LampGrid() : cells(sizes.size() * layers * side * side), strengths(cells.size()) {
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
    publish();
}

void LampGrid::rebuild(Vector3 viewer, std::vector<LampSphere> fixed, const std::vector<Slab>& slabs) {
    lamps = std::move(fixed);
    fixedCount = lamps.size();
    replaced.clear();
    for (auto& list : cells)
        list.fill(none);
    std::vector<const Slab*> near;
    std::vector<std::pair<size_t, uint8_t>> hidden;
    for (int level = 0; level < static_cast<int>(sizes.size()); ++level) {
        const float size = sizes[level];
        const auto corner = [&](float value, int count) { return (std::round(value / size) - count / 2) * size; };
        places[level] = {corner(viewer.x, side), corner(viewer.y, layers), corner(viewer.z, side), size};
        for (size_t i = 0; i < lamps.size(); ++i) {
            const auto index = static_cast<uint8_t>(i);
            near.clear();
            for (const auto& slab : slabs)
                if (slab.meets(lamps[i])) near.push_back(&slab);
            insert(level, index, [&](size_t cell, Vector3 center) {
                const auto hides = [&](const Slab* slab) { return slab->hides(lamps[i], center, size); };
                if (std::any_of(near.begin(), near.end(), hides)) hidden.emplace_back(cell, index);
                else put(cell, index, strength(lamps[i], center));
            });
        }
    }
    for (const auto& [cell, index] : hidden) put(cell, index, hiddenStrength);
}

bool LampGrid::move(const std::vector<LampSphere>& moving) {
    const bool cleared = !replaced.empty();
    for (auto it = replaced.rbegin(); it != replaced.rend(); ++it) {
        cells[it->cell][it->place] = it->index;
        strengths[it->cell][it->place] = it->strength;
    }
    replaced.clear();
    lamps.resize(fixedCount);
    lamps.insert(lamps.end(), moving.begin(), moving.end());
    for (int level = 0; level < static_cast<int>(sizes.size()); ++level) {
        for (size_t i = fixedCount; i < lamps.size(); ++i) {
            const auto index = static_cast<uint8_t>(i);
            insert(level, index,
                   [&](size_t cell, Vector3 center) { put(cell, index, strength(lamps[i], center)); });
        }
    }
    return cleared || !replaced.empty();
}

void LampGrid::publish() const {
#ifndef RPC_GPU
    glActiveTexture(GL_TEXTURE0 + lampCellUnit);
    glBindTexture(GL_TEXTURE_3D, texture);
    glTexSubImage3D(GL_TEXTURE_3D, 0, 0, 0, 0, side, side, static_cast<int>(sizes.size()) * layers,
                    GL_RGBA_INTEGER, GL_UNSIGNED_INT, cells.data());
    glActiveTexture(GL_TEXTURE0);
#endif
}

// Visit every cell that the light reaches.
template <class Visit> void LampGrid::insert(int level, uint8_t index, Visit visit) {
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
                if (lamp.beam && !lamp.beam->lights(center, size)) continue;
                visit(((level * layers + y) * side + z) * side + x, center);
            }
        }
    }
}

// A full list drops the lamp that adds the least light to its cell. A moving lamp notes what it replaces.
void LampGrid::put(size_t cell, uint8_t index, float strength) {
    auto& list = cells[cell];
    auto& known = strengths[cell];
    auto place = std::find(list.begin(), list.end(), none) - list.begin();
    if (place == listed) {
        place = std::min_element(known.begin(), known.end()) - known.begin();
        if (known[place] >= strength) return;
    }
    if (index >= fixedCount) replaced.push_back({cell, static_cast<uint8_t>(place), list[place], known[place]});
    list[place] = index;
    known[place] = strength;
}
} // namespace rpc
