#include "noise.hpp"

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <numbers>

namespace {
// The same sequence on every platform, unlike the distributions of the standard library.
uint32_t hash(uint32_t x, uint32_t y, uint32_t seed) {
    uint32_t h = x * 0x8da6b343u + y * 0xd8163841u + seed * 0xcb1ab31fu;
    h = (h ^ (h >> 13)) * 0x5bd1e995u;
    h = (h ^ (h >> 15)) * 0x27d4eb2du;
    return h ^ (h >> 16);
}

float random(int x, int y, uint32_t seed) {
    return static_cast<float>(hash(x, y, seed) >> 8) / 16777216.0f;
}

// Compute each direction once. The last row and column repeat the first across the tile seam.
struct Octave {
    int cells;
    std::vector<std::array<float, 2>> directions;

    Octave(int cells, uint32_t seed) : cells(cells), directions((cells + 1) * (cells + 1)) {
        for (int y = 0; y <= cells; ++y) {
            for (int x = 0; x <= cells; ++x) {
                const float angle = 2 * std::numbers::pi_v<float> * random(x % cells, y % cells, seed);
                directions[y * (cells + 1) + x] = {std::cos(angle), std::sin(angle)};
            }
        }
    }

    float gradient(float u, float v) const;
};

float Octave::gradient(float u, float v) const {
    const float x = u * cells, y = v * cells;
    const int i = static_cast<int>(x), j = static_cast<int>(y);
    const float fx = x - i, fy = y - j;
    const auto corner = [&](int dx, int dy) {
        const auto [gx, gy] = directions[(j + dy) * (cells + 1) + i + dx];
        return gx * (fx - dx) + gy * (fy - dy);
    };
    const auto fade = [](float t) { return t * t * t * (t * (t * 6 - 15) + 10); };
    const float sx = fade(fx), sy = fade(fy);
    return std::lerp(std::lerp(corner(0, 0), corner(1, 0), sx), std::lerp(corner(0, 1), corner(1, 1), sx),
                     sy);
}

// The smallest features stay several texels wide. Noise from texel to texel would sparkle in motion.
class Clouds {
  public:
    Clouds(int cells, uint32_t seed, int count) {
        for (int i = 0; i < count; ++i, cells *= 2)
            octaves.emplace_back(cells, seed + i);
    }

    float operator()(float u, float v) const {
        float sum = 0, weight = 0.95f;
        for (const auto& octave : octaves) {
            sum += weight * octave.gradient(u, v);
            weight *= 0.52f;
        }
        return 0.5f + 0.5f * sum;
    }

  private:
    std::vector<Octave> octaves;
};

// Distance to the nearest of one scattered point per cell, for leaves, gravel and drops.
float cells(float u, float v, int count, uint32_t seed) {
    const float x = u * count, y = v * count;
    const int i = static_cast<int>(x), j = static_cast<int>(y);
    float nearest = 4;
    for (int dx = -1; dx <= 1; ++dx) {
        for (int dy = -1; dy <= 1; ++dy) {
            const int cx = (i + dx + count) % count, cy = (j + dy + count) % count;
            const float px = i + dx + random(cx, cy, seed) - x, py = j + dy + random(cx, cy, seed + 1) - y;
            nearest = std::min(nearest, px * px + py * py);
        }
    }
    return std::sqrt(nearest);
}

unsigned char byte(float value) {
    return static_cast<unsigned char>(std::lround(std::clamp(value, 0.0f, 1.0f) * 255));
}

} // namespace

namespace rpc {
// Red holds soft clouds, green small grains, blue cells and alpha a second, finer cloud layer.
std::vector<NoisePixel> noisePixels() {
    const Clouds broad(6, 11, 5), grains(110, 97, 2), fine(21, 37, 4);
    std::vector<NoisePixel> pixels(noiseSide * noiseSide);
    for (int y = 0; y < noiseSide; ++y) {
        for (int x = 0; x < noiseSide; ++x) {
            const float u = (x + 0.5f) / noiseSide, v = (y + 0.5f) / noiseSide;
            pixels[y * noiseSide + x] = {byte(broad(u, v)), byte(grains(u, v)), byte(cells(u, v, 48, 61)),
                                         byte(fine(u, v))};
        }
    }
    return pixels;
}

#ifndef RPC_GPU
// A tiling texture that stays calm at any distance and at a flat angle.
Noise::Noise() {
    auto pixels = noisePixels();
    map = LoadTextureFromImage({pixels.data(), noiseSide, noiseSide, 1, PIXELFORMAT_UNCOMPRESSED_R8G8B8A8});
    GenTextureMipmaps(&map);
    SetTextureFilter(map, TEXTURE_FILTER_TRILINEAR);
    SetTextureFilter(map, TEXTURE_FILTER_ANISOTROPIC_4X);
    SetTextureWrap(map, TEXTURE_WRAP_REPEAT);
}
#endif
} // namespace rpc
