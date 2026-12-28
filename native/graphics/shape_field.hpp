#pragma once

#include <cmath>
#include <vector>

namespace rpc {
struct Offset {
    float x{}, y{}, z{};

    Offset operator+(const Offset& o) const { return {x + o.x, y + o.y, z + o.z}; }
    Offset operator-(const Offset& o) const { return {x - o.x, y - o.y, z - o.z}; }
    Offset operator*(float s) const { return {x * s, y * s, z * s}; }
    bool operator==(const Offset&) const = default;
};

// Move the points and turn their normals with the cofactor matrix of the local change.
template <class Field>
void fitField(std::vector<float>& positions, std::vector<float>& normals, const Field& field) {
    constexpr float step = 0.0005f;
    auto cross = [](const Offset& a, const Offset& b) {
        return Offset{a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x};
    };
    auto write = [](std::vector<float>& data, std::size_t i, const Offset& p) {
        data[i] = p.x;
        data[i + 1] = p.y;
        data[i + 2] = p.z;
    };
    for (std::size_t i = 0; i + 2 < positions.size() && i + 2 < normals.size(); i += 3) {
        const Offset p{positions[i], positions[i + 1], positions[i + 2]}, move = field.at(p);
        auto slope = [&](const Offset& axis) {
            return (field.at(p + axis * step) - field.at(p - axis * step)) * (0.5f / step);
        };
        Offset dx = slope({1, 0, 0}), dy = slope({0, 1, 0}), dz = slope({0, 0, 1});
        if (move == Offset{} && dx == Offset{} && dy == Offset{} && dz == Offset{}) continue;
        dx.x += 1;
        dy.y += 1;
        dz.z += 1;
        const Offset n = cross(dy, dz) * normals[i] + cross(dz, dx) * normals[i + 1] + cross(dx, dy) * normals[i + 2];
        write(positions, i, p + move);
        const float length = std::sqrt(n.x * n.x + n.y * n.y + n.z * n.z);
        if (length > 0) write(normals, i, n * (1 / length));
    }
}
} // namespace rpc
