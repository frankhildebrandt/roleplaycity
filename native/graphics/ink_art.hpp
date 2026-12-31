#pragma once

#include "color.hpp"
#include "ink_layer.hpp"
#include "ink_sheet.hpp"
#include <memory>
#include <mutex>

namespace rpc::tattoos {
constexpr int bandWidth = 224;
constexpr std::array<uint32_t, 8> dyes{
    0x18202d, 0x101116, 0x186769, 0x174584, 0x92273c, 0x4d505d, 0x614086, 0x884a32,
};

// Generate only the mip chains that have actually been placed. A band has its own 224-pixel period.
class Artwork {
    struct Level {
        int width, height, pitch;
        const Color* pixels;
        std::vector<Color> storage;
    };
    std::vector<Level> levels;
    bool flash, wrap;

    static Color mix(Color a, Color b, float t) {
        auto channel = [t](int x, int y) { return uint8_t(x + (y - x) * t + 0.5f); };
        return {channel(a.r, b.r), channel(a.g, b.g), channel(a.b, b.b), channel(a.a, b.a)};
    }

    // Seven columns become four at band level six. Weight the partial texels at the box edges.
    static Color horizontal(const Color* row, int width, int x) {
        if (width % 2 == 0) return mix(row[2 * x], row[2 * x + 1], 0.5f);
        const int step = (width + 1) / 2;
        int i = x * width / step;
        Color value = row[i];
        int sum = (i + 1) * step - x * width;
        while (sum < width) {
            const int weight = std::min(step, width - sum);
            sum += weight;
            value = mix(value, row[++i], float(weight) / sum);
        }
        return value;
    }

    Artwork(int motif, bool repeated) : flash(motif < 32), wrap(repeated) {
        const bool engraved = motif >= EngravedSheet::first;
        const int side = engraved ? EngravedSheet::side : cell;
        const int inset = wrap ? (cell - bandWidth) / 2 * side / cell : 0;
        const int width = side - 2 * inset;
        // Both kinds end with a pair of rows. Pixel pointers stay valid because no level is added later.
        levels.resize(engraved ? 9 : 8);
        if (engraved) {
            levels[0] = {width, side, width, nullptr, EngravedSheet::load(motif, inset)};
            levels[0].pixels = levels[0].storage.data();
        } else {
            levels[0] = {width, side, InkSheet::stride, InkSheet::load(motif) + inset, {}};
        }
        for (size_t i = 1; i < levels.size(); ++i) {
            const auto& src = levels[i - 1];
            auto& dst = levels[i];
            dst.width = dst.pitch = (src.width + 1) / 2;
            dst.height = src.height / 2;
            dst.storage.reserve(dst.width * dst.height);
            for (int y = 0; y < dst.height; ++y) {
                const auto* top = src.pixels + 2 * y * src.pitch;
                const auto* bottom = top + src.pitch;
                for (int x = 0; x < dst.width; ++x)
                    dst.storage.push_back(
                        mix(horizontal(top, src.width, x), horizontal(bottom, src.width, x), 0.5f));
            }
            dst.pixels = dst.storage.data();
        }
    }

  public:
    static const Artwork& get(int motif, bool wrap) {
        struct Entry {
            std::once_flag init;
            std::unique_ptr<Artwork> art;
        };
        static std::array<std::array<Entry, 2>, designs> cache;
        auto& slot = cache.at(motif)[wrap];
        std::call_once(slot.init, [&] { slot.art.reset(new Artwork(motif, wrap)); });
        return *slot.art;
    }

    int lod(Vector2 dx, Vector2 dy) const {
        const auto& base = levels.front();
        const float aspect = float(base.width) / base.height;
        dx.x *= aspect;
        dy.x *= aspect;
        const float footprint = std::max(Vector2LengthSqr(dx), Vector2LengthSqr(dy)) * base.height * base.height;
        return std::min(int(levels.size()) - 1, int(0.5f * std::log2(std::max(1.0f, footprint))));
    }

    Color sample(int dye, Vector2 p, int level) const {
        if (p.y < 0 || p.y >= 1 || (!wrap && (p.x < 0 || p.x >= 1))) return {};
        const auto& mip = levels[level];
        const float v = std::clamp(p.y * mip.height - 0.5f, 0.0f, float(mip.height - 1));
        const int y = std::min(int(v), mip.height - 2);
        const auto* row = mip.pixels + y * mip.pitch;
        const float u = wrap ? (p.x - std::floor(p.x)) * mip.width - 0.5f
                             : std::clamp(p.x * mip.width - 0.5f, 0.0f, float(mip.width - 1));
        const int x = int(std::floor(u));
        const int left = x < 0 ? mip.width - 1 : x;
        const int right = x + 1 == mip.width ? (wrap ? 0 : x) : x + 1;
        auto c = mix(mix(row[left], row[right], u - x),
                     mix(row[mip.pitch + left], row[mip.pitch + right], u - x), v - y);
        if (!c.a || (dye == 9 && !flash)) return c;
        const int light = (c.r + 2 * c.g + c.b) / 4;
        if (dye == 10 && !flash) {
            const auto grey = uint8_t(light);
            return {grey, grey, grey, c.a};
        }
        auto tint = dye == 9    ? mix(color(0xda295b), color(0x1265b8), p.y)
                    : dye == 10 ? color(0x101010)
                                : color(dyes[dye - 1]);
        auto channel = [&](int n) {
            return uint8_t((n * (flash ? c.a : c.a - light) + (flash ? 0 : light * 205)) / 255);
        };
        return {channel(tint.r), channel(tint.g), channel(tint.b), c.a};
    }
};
} // namespace rpc::tattoos
