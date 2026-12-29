#include "photo_codec.hpp"

#include <algorithm>
#include <array>
#include <cstdint>

namespace rpc::photo {
namespace {
uint16_t pack(Color color) {
    const int r = (color.r * 31 + 127) / 255, g = (color.g * 63 + 127) / 255, b = (color.b * 31 + 127) / 255;
    return uint16_t(r << 11 | g << 5 | b);
}

Color unpack(unsigned value) {
    const auto channel = [](unsigned n, unsigned top) { return uint8_t((n * 255 + top / 2) / top); };
    return {channel(value >> 11, 31), channel((value >> 5) & 63, 63), channel(value & 31, 31), 255};
}

// All byte patterns describe an opaque, fixed-size picture. There are no embedded dimensions or formats.
std::array<Color, 4> palette(unsigned first, unsigned last) {
    const auto mix = [](Color a, Color b) -> Color {
        return {uint8_t((2 * a.r + b.r + 1) / 3), uint8_t((2 * a.g + b.g + 1) / 3),
                uint8_t((2 * a.b + b.b + 1) / 3), 255};
    };
    const auto a = unpack(first), b = unpack(last);
    return {a, mix(a, b), mix(b, a), b};
}

int distance(Color a, Color b) {
    const auto r = a.r - b.r, g = a.g - b.g, bDiff = a.b - b.b;
    return r * r + 2 * g * g + bDiff * bDiff;
}

// Average the covered source pixels before fitting the block to the two most distinct colours.
Color sample(const Color* pixels, int side, bool flip, int x, int y) {
    if (flip) y = edge - 1 - y;
    const int left = x * side / edge, top = y * side / edge;
    const int right = std::max(left + 1, (x + 1) * side / edge);
    const int bottom = std::max(top + 1, (y + 1) * side / edge);
    int r = 0, g = 0, b = 0;
    for (int j = top; j < bottom; ++j) {
        for (int i = left; i < right; ++i) {
            const auto& c = pixels[j * side + i];
            r += c.r;
            g += c.g;
            b += c.b;
        }
    }
    const int count = (right - left) * (bottom - top);
    return {uint8_t(r / count), uint8_t(g / count), uint8_t(b / count), 255};
}

void encodeBlock(const std::array<Color, 16>& block, unsigned char* out) {
    int span = -1;
    uint16_t a{}, b{};
    for (int i = 0; i < 16; ++i) {
        for (int j = 0; j < i; ++j) {
            const auto d = distance(block[i], block[j]);
            if (d <= span) continue;
            span = d;
            a = pack(block[i]);
            b = pack(block[j]);
        }
    }
    out[0] = a & 255;
    out[1] = a >> 8;
    out[2] = b & 255;
    out[3] = b >> 8;
    const auto colors = palette(a, b);
    for (int i = 0; i < 16; ++i) {
        int best = 0;
        for (int k = 1; k < 4; ++k)
            if (distance(block[i], colors[k]) < distance(block[i], colors[best])) best = k;
        out[4 + i / 4] |= best << (2 * (i % 4));
    }
}
} // namespace

std::string encode(const Color* square, int side, bool flip) {
    if (!square || side < 1 || side > 8192) return {};
    std::string result(bytes, '\0');
    auto* out = reinterpret_cast<unsigned char*>(result.data());
    std::array<Color, 16> block;
    for (int y = 0; y < edge; y += 4) {
        for (int x = 0; x < edge; x += 4) {
            for (int i = 0; i < 16; ++i)
                block[i] = sample(square, side, flip, x + i % 4, y + i / 4);
            encodeBlock(block, out);
            out += 8;
        }
    }
    return result;
}

std::vector<Color> decode(std::string_view data) {
    if (data.size() != bytes) return {};
    std::vector<Color> pixels(edge * edge);
    const auto* src = reinterpret_cast<const unsigned char*>(data.data());
    for (int y = 0; y < edge; y += 4) {
        for (int x = 0; x < edge; x += 4) {
            const auto colors = palette(src[0] | src[1] << 8, src[2] | src[3] << 8);
            for (int i = 0; i < 16; ++i) {
                const int code = src[4 + i / 4] >> (2 * (i % 4));
                pixels[(y + i / 4) * edge + x + i % 4] = colors[code & 3];
            }
            src += 8;
        }
    }
    return pixels;
}
} // namespace rpc::photo
