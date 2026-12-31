#pragma once

#include "glsl.hpp"
#include "graphics/noise.hpp"

#include <numbers>
#include <vector>

// Run shaders/textile.glsl on the CPU with the renderer's own noise, its mip chain and fourfold anisotropy.
namespace cloth {
using namespace glsl;

struct Level {
    int side;
    std::vector<vec4> texels;

    vec4 at(int x, int y) const { return texels[(y & (side - 1)) * side + (x & (side - 1))]; }

    vec4 bilinear(vec2 uv) const {
        const float x = uv.x * side - 0.5f, y = uv.y * side - 0.5f;
        const int i = int(std::floor(x)), j = int(std::floor(y));
        const float u = x - i, v = y - j;
        return (at(i, j) * (1 - u) + at(i + 1, j) * u) * (1 - v) + (at(i, j + 1) * (1 - u) + at(i + 1, j + 1) * u) * v;
    }
};

inline std::vector<Level> mipmaps() {
    std::vector<Level> levels{{rpc::noiseSide, {}}};
    for (const auto& p : rpc::noisePixels())
        levels[0].texels.push_back(vec4(p[0], p[1], p[2], p[3]) * (1 / 255.0));
    while (levels.back().side > 1) {
        const Level& fine = levels.back();
        Level half{fine.side / 2, {}};
        for (int y = 0; y < fine.side; y += 2)
            for (int x = 0; x < fine.side; x += 2)
                half.texels.push_back(
                    (fine.at(x, y) + fine.at(x + 1, y) + fine.at(x, y + 1) + fine.at(x + 1, y + 1)) * 0.25);
        levels.push_back(std::move(half));
    }
    return levels;
}

inline const std::vector<Level> noiseMap = mipmaps();

inline vec4 textureGrad(const std::vector<Level>& map, vec2 uv, vec2 dx, vec2 dy) {
    const float side = float(map[0].side), a = length(dx) * side, b = length(dy) * side;
    const vec2 major = a > b ? dx : dy;
    const float longest = std::max(a, b), shortest = std::max(std::min(a, b), 1e-6f);
    // Spread four samples over whatever the footprint is longer than wide, without a jump between their numbers.
    // A footprint without any size counts as square.
    const float ratio = std::clamp(longest / shortest, 1.0f, 4.0f);
    const float level = std::clamp(std::log2(std::max(longest / ratio, 1e-6f)), 0.0f, float(map.size() - 1));
    const int low = int(level), high = std::min(low + 1, int(map.size() - 1));
    vec4 sum;
    for (int i = 0; i < 4; ++i) {
        const vec2 at = uv + major * ((i / 3.0 - 0.5) * (1 - 1 / ratio));
        sum = sum + map[low].bilinear(at) * (1 - (level - low)) + map[high].bilinear(at) * (level - low);
    }
    return sum * 0.25;
}

inline vec3 origin, offset, stepX, stepY;
#include "../shaders/tile.glsl"

struct Face {
    vec3 side, up;
};
const Face level = Face(vec3(1.0, 0.0, 0.0), vec3(0.0, 0.0, 1.0));

inline vec2 pattern(Face face, float scale) {
    return vec2(tiled(face.side * scale, origin, offset), tiled(face.up * scale, origin, offset));
}
inline vec2 along(Face face, vec3 p) { return vec2(dot(p, face.side), dot(p, face.up)); }
inline vec4 noiseOn(Face face, float scale) {
    return textureGrad(noiseMap, pattern(face, scale), scale * along(face, stepX), scale * along(face, stepY));
}
#include "../shaders/textile.glsl"
} // namespace cloth
