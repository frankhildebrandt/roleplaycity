#pragma once

#include <raylib.h>

#include <algorithm>
#include <array>
#include <bit>
#include <cmath>
#include <cstdint>
#include <fstream>
#include <stdexcept>
#include <string_view>
#include <vector>

namespace rpc::tattoos {
constexpr int regionCount = 48;
constexpr int motifCount = 32;
constexpr int cell = 256;

struct Corner {
    uint16_t u, v;
    int16_t x, y;
};

struct Region {
    uint16_t travelX, travelY;
    std::vector<Corner> vertices;
    std::vector<std::array<uint16_t, 3>> triangles;
};

using Regions = std::array<std::array<Region, regionCount>, 2>;

// The generator keeps distinct skin UVs at seams but assigns them the same design coordinates.
inline Regions loadRegions() {
    static_assert(std::endian::native == std::endian::little && sizeof(Corner) == 8);
    std::ifstream file("assets/characters/ink/regions.bin", std::ios::binary);
    auto read = [&](auto* data, size_t count) {
        if (!file.read(reinterpret_cast<char*>(data), sizeof(*data) * count))
            throw std::runtime_error("Missing or incomplete tattoo regions");
    };
    char magic[8];
    read(magic, sizeof(magic));
    if (std::string_view(magic, sizeof(magic)) != "RPCINK1\n")
        throw std::runtime_error("Unsupported tattoo regions");
    Regions result;
    for (auto& body : result) {
        for (auto& region : body) {
            std::array<uint16_t, 4> header;
            read(header.data(), header.size());
            const auto [vertices, triangles, x, y] = header;
            region.travelX = x;
            region.travelY = y;
            region.vertices.resize(vertices);
            region.triangles.resize(triangles);
            read(region.vertices.data(), vertices);
            read(region.triangles.data(), triangles);
            for (const auto& face : region.triangles)
                if (std::max({face[0], face[1], face[2]}) >= vertices)
                    throw std::runtime_error("Invalid tattoo triangle");
        }
    }
    return result;
}

struct Mask {
    const uint8_t* pixels;
    int side;

    // Clip both bilinear taps to one cell, even at the edge of a rotated design.
    float sample(Vector2 p) const {
        if (p.x < 0 || p.y < 0 || p.x >= cell || p.y >= cell) return 0;
        const float k = float(side) / cell;
        const float u = std::clamp(p.x * k - 0.5f, 0.0f, float(side - 1));
        const float v = std::clamp(p.y * k - 0.5f, 0.0f, float(side - 1));
        const int x = std::min(int(u), side - 2), y = std::min(int(v), side - 2);
        const auto* top = pixels + y * side * 8 + x;
        const auto* bottom = top + side * 8;
        const float a = top[0] + (top[1] - top[0]) * (u - x);
        const float b = bottom[0] + (bottom[1] - bottom[0]) * (u - x);
        return a + (b - a) * (v - y);
    }
};

class Flash {
  public:
    // Keep only coverage. Each power-of-two reduction stays inside the original cells.
    Flash() {
        levels[0].resize(cell * cell * motifCount);
        const auto atlas = LoadImage("assets/characters/ink/flash.png");
        if (!atlas.data || atlas.width != 8 * cell || atlas.height != 4 * cell ||
            atlas.format != PIXELFORMAT_UNCOMPRESSED_R8G8B8A8) {
            if (atlas.data) UnloadImage(atlas);
            throw std::runtime_error("Expected a 2048x1024 RGBA tattoo atlas");
        }
        const auto* rgba = static_cast<const uint8_t*>(atlas.data);
        for (size_t i = 0; i < levels[0].size(); ++i)
            levels[0][i] = rgba[4 * i + 3];
        UnloadImage(atlas);
        for (size_t level = 1; level < levels.size(); ++level) {
            const int width = (8 * cell) >> level;
            levels[level].resize(levels[level - 1].size() / 4);
            for (int y = 0; y < width / 2; ++y) {
                const auto* top = levels[level - 1].data() + 4 * y * width;
                const auto* bottom = top + 2 * width;
                for (int x = 0; x < width; ++x) {
                    const int i = x * 2;
                    levels[level][y * width + x] = (top[i] + top[i + 1] + bottom[i] + bottom[i + 1] + 2) / 4;
                }
            }
        }
    }

    // Sample the finer adjacent level. Rounding up blurs small lines on wrists and hands.
    Mask select(int motif, float footprintSquared) const {
        const float lod = 0.5f * std::log2(std::max(1.0f, footprintSquared));
        const int level = std::min(int(lod), int(levels.size()) - 1);
        const int side = cell >> level;
        const auto offset = ((motif / 8) * side * 8 + motif % 8) * side;
        return {levels[level].data() + offset, side};
    }

  private:
    std::array<std::vector<uint8_t>, 8> levels;
};
} // namespace rpc::tattoos
