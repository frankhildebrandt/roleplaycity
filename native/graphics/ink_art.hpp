#pragma once

#include "color.hpp"
#include "gpu/mesh_image.hpp"
#include "tattoos_data.hpp"
#include <raymath.h>

namespace rpc::tattoos {
constexpr std::array<uint32_t, 8> dyes{
    0x18202d, 0x101116, 0x186769, 0x174584, 0x92273c, 0x4d505d, 0x614086, 0x884a32,
};

// Two sheets share the same 8x4 grid. Build premultiplied mip levels to retain fine linework.
class Artwork {
    using Level = std::vector<Color>;
    std::array<Level, 8> levels;

    static Color mix(Color a, Color b, float t) {
        auto channel = [t](int x, int y) { return uint8_t(x + (y - x) * t + 0.5f); };
        return {channel(a.r, b.r), channel(a.g, b.g), channel(a.b, b.b), channel(a.a, b.a)};
    }

  public:
    Artwork() {
        for (auto file : {"assets/characters/ink/flash.png", "assets/characters/ink/nocturne.png"}) {
            MeshImage image(LoadImage(file));
            if (!image.image.data || image.image.width != 8 * cell || image.image.height != 4 * cell ||
                image.image.format != PIXELFORMAT_UNCOMPRESSED_R8G8B8A8)
                throw std::runtime_error("Invalid tattoo sheet");
            auto* p = static_cast<Color*>(image.image.data);
            for (int i = 0; i < 32 * cell * cell; ++i) {
                auto c = p[i];
                auto premultiply = [&](int v) { return uint8_t((v * c.a + 127) / 255); };
                levels[0].push_back({premultiply(c.r), premultiply(c.g), premultiply(c.b), c.a});
            }
        }
        for (size_t i = 1; i < levels.size(); ++i) {
            const int w = (8 * cell) >> i;
            levels[i].reserve(w * w);
            for (int y = 0; y < w; ++y) {
                for (int x = 0; x < w; ++x) {
                    const auto* top = &levels[i - 1][4 * y * w + 2 * x];
                    const auto* bottom = top + 2 * w;
                    levels[i].push_back(
                        mix(mix(top[0], top[1], 0.5f), mix(bottom[0], bottom[1], 0.5f), 0.5f));
                }
            }
        }
    }

    Color sample(int motif, int dye, Vector2 p, int level) const {
        if (p.x < 0 || p.x >= 1 || p.y < 0 || p.y >= 1) return {};
        const int size = cell >> level, width = size * 8;
        const float u = std::clamp(p.x * size - 0.5f, 0.0f, float(size - 1));
        const float v = std::clamp(p.y * size - 0.5f, 0.0f, float(size - 1));
        const int x = std::min(int(u), size - 2), y = std::min(int(v), size - 2);
        const auto* row = &levels[level][(motif / 8 * size + y) * width + motif % 8 * size + x];
        auto c = mix(mix(row[0], row[1], u - x), mix(row[width], row[width + 1], u - x), v - y);
        if (!c.a || (dye == 9 && motif >= 32)) return c;
        const int light = (c.r + 2 * c.g + c.b) / 4;
        if (dye == 10 && motif >= 32) {
            const auto grey = uint8_t(light);
            return {grey, grey, grey, c.a};
        }
        auto tint = dye == 9    ? mix(color(0xda295b), color(0x1265b8), p.y)
                    : dye == 10 ? color(0x101010)
                                : color(dyes[dye - 1]);
        auto channel = [&](int n) {
            return uint8_t((n * (motif < 32 ? c.a : c.a - light) + (motif < 32 ? 0 : light * 205)) / 255);
        };
        return {channel(tint.r), channel(tint.g), channel(tint.b), c.a};
    }
};
} // namespace rpc::tattoos
