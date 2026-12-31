#pragma once

#include <raylib.h>

#include <array>
#include <cmath>
#include <span>
#include <stdexcept>

namespace rpc {
// The ground for the grass around the camera. It keeps five by five tiles, and a tile replaces the one that stood
// five tiles away. The layout must match shaders/lawn.glsl.
class LawnTiles {
  public:
    static constexpr int side = 24, across = 5, width = side * across;
    static constexpr float spacing = 2;
    // Height, cover, packed colour and length of the blades at one vertex of the terrain.
    using Sample = Vector4;

    // The middle of a tile is a multiple of its size.
    void fill(float x, float z, std::span<const Sample> samples) {
        if (samples.size() != side * side) throw std::invalid_argument("Invalid lawn samples");
        const int column = wrap(tileOf(x), across), row = wrap(tileOf(z), across);
        corners[row * across + column] = {x, z, 0, 1};
        for (int i = 0; i < side; ++i)
            for (int j = 0; j < side; ++j)
                ground[(row * side + i) * width + column * side + j] = samples[i * side + j];
    }
    // The vertex in this column and row of the endless terrain, null without its tile.
    const Sample* at(int column, int row) const {
        const int i = tileOf(column * spacing), j = tileOf(row * spacing);
        const auto& corner = corners[wrap(j, across) * across + wrap(i, across)];
        if (corner.w == 0 || corner.x != i * side * spacing || corner.y != j * side * spacing) return nullptr;
        return &ground[wrap(row, width) * width + wrap(column, width)];
    }
    const std::array<Vector4, across * across>& tiles() const { return corners; }
    const std::array<Sample, width * width>& samples() const { return ground; }

  private:
    static int tileOf(float at) { return int(std::floor(at / (side * spacing))); }
    static int wrap(int value, int size) { return ((value % size) + size) % size; }

    std::array<Vector4, across * across> corners{};
    std::array<Sample, width * width> ground{};
};
} // namespace rpc
