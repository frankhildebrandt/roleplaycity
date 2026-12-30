#pragma once

#include <raylib.h>

#include <array>
#include <cmath>
#include <span>
#include <stdexcept>

namespace rpc {
// The ground for the grass around the camera. It keeps three by three tiles, and a tile replaces the one that stood
// three tiles away. The layout must match shaders/lawn.glsl.
class LawnTiles {
  public:
    static constexpr int side = 24, across = 3, width = side * across;
    static constexpr float spacing = 2;
    // Height, cover, packed colour and length of the blades at one vertex of the terrain.
    using Sample = Vector4;

    // The middle of a tile is a multiple of its size.
    void fill(float x, float z, std::span<const Sample> samples) {
        if (samples.size() != side * side) throw std::invalid_argument("Invalid lawn samples");
        const int column = place(x), row = place(z);
        corners[row * across + column] = {x, z, 0, 1};
        for (int i = 0; i < side; ++i)
            for (int j = 0; j < side; ++j)
                ground[(row * side + i) * width + column * side + j] = samples[i * side + j];
    }
    const std::array<Vector4, across * across>& tiles() const { return corners; }
    const std::array<Sample, width * width>& samples() const { return ground; }

  private:
    static int place(float at) {
        const int tile = int(std::floor(at / (side * spacing)));
        return ((tile % across) + across) % across;
    }

    std::array<Vector4, across * across> corners{};
    std::array<Sample, width * width> ground{};
};
} // namespace rpc
