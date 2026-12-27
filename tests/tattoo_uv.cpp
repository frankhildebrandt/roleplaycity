// Standalone regression test for the CPU compositor. Run with sh tests/tattoo_uv.sh.
#include "graphics/tattoos.hpp"

#include <algorithm>
#include <array>
#include <chrono>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <filesystem>
#include <stdexcept>
#include <string>
#include <vector>

namespace {
using rpc::applyTattoos;
constexpr std::string_view symbols = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-_";
constexpr int side = 2048;
constexpr Color base{220, 220, 220, 71};

void check(bool ok, const std::string& message) {
    if (!ok) throw std::runtime_error(message);
}

std::string code(int region, int id = 1, int color = 2, int size = 5, int angle = 0, int x = 8, int y = 8) {
    return {symbols[region], symbols[id], symbols[color], symbols[size],
            symbols[angle],  symbols[x],  symbols[y]};
}

// The off-centre dot detects mirroring. Solid cells expose cracks, repeated blends and cross-cell sampling.
void makeAtlas() {
    std::filesystem::current_path("build-next-tattoo-uv/fixture");
    auto atlas = GenImageColor(2048, 1024, WHITE);
    auto* pixels = static_cast<Color*>(atlas.data);
    for (int y = 0; y < atlas.height; ++y) {
        for (int x = 0; x < atlas.width; ++x) {
            const int id = (y / 256) * 8 + x / 256 + 1;
            const int dx = x % 256 - 128, dy = y % 256 - 64;
            auto& alpha = pixels[y * atlas.width + x].a;
            if (id == 2) alpha = 0;
            if (id == 3) alpha = 128;
            if (id == 4) alpha = dx * dx + dy * dy < 32 * 32 ? 255 : 0;
            if (id >= 5) alpha = 30 + id * 6;
        }
    }
    check(ExportImage(atlas, "assets/characters/ink/flash.png"), "fixture atlas");
    UnloadImage(atlas);
}

// The reference points are opposite UV corners of shared MakeHuman vertices.
void coverage(int body) {
    std::vector<Color> pixels(side * side);
    Image skin{pixels.data(), side, side, 1, PIXELFORMAT_UNCOMPRESSED_R8G8B8A8};
    auto inked = [&](int x, int y) { return pixels[y * side + x].r == 40; };
    for (int region = 1; region <= 48; ++region) {
        std::fill(pixels.begin(), pixels.end(), base);
        applyTattoos(skin, body, code(region));
        int area = 0;
        for (const auto& p : pixels) {
            if (p.r == base.r) continue;
            if (p.r != 40 || p.g != 41 || p.b != 46 || p.a != base.a)
                throw std::runtime_error("repeated blend or alpha change in region " +
                                         std::to_string(region));
            ++area;
        }
        check(area > 1500 && area < 150000, "missing or excessive area " + std::to_string(region));
        if (region == 6) check(inked(1584, 1698) && inked(1584, 418), "head seam");
        if (region == 16) check(inked(270, 695) && inked(1287, 695), "back seam");
        if (region == 17) check(inked(1267, 622) && inked(1139, 142), "shoulder blade seam");
        if (region == 29) check(inked(1431, 338) && !inked(127, 338), "left forearm");
        if (region == 36) check(inked(981, 1853) && !inked(1321, 1854), "right hand");
        if (region == 45) check(inked(659, 1763) && inked(1206, 1754), "ankle seam");
        if (region == 48) check(inked(167, 1848) && !inked(629, 1848), "right foot");
    }
}

// Check the wire palette and make sure pigment follows skin brightness on RGB images.
void palette() {
    constexpr std::array<int, 8> dyes{
        0x18202d, 0x101116, 0x186769, 0x174584, 0x92273c, 0x4d505d, 0x614086, 0x884a32,
    };
    std::vector<uint8_t> rgb(512 * 512 * 3);
    Image skin{rgb.data(), 512, 512, 1, PIXELFORMAT_UNCOMPRESSED_R8G8B8};
    for (int level : {40, 220}) {
        for (size_t i = 0; i < dyes.size(); ++i) {
            std::fill(rgb.begin(), rgb.end(), level);
            applyTattoos(skin, 1, code(20, 1, i + 1));
            for (int c = 0; c < 3; ++c) {
                const int ink = dyes[i] >> (16 - 8 * c) & 255;
                const double value = 0.12 * level + 0.88 * ink * (level == 40 ? 0.25 : 1);
                check(rgb[3 * (213 * 512 + 195) + c] == int(value + 0.5), "ink colour or skin tone");
            }
        }
    }
}

struct Bounds {
    int count = 0;
    double x = 0, y = 0;
};

void controls() {
    std::vector<Color> pixels(side * side, base);
    Image skin{pixels.data(), side, side, 1, PIXELFORMAT_UNCOMPRESSED_R8G8B8A8};
    for (auto invalid : {"", "111508", "0115088", "n115088", "1X15088", "1195088", "111A088", "1115O88",
                         "11150H8", "111508?", "11150881115088", "1115088211508?"})
        applyTattoos(skin, 1, invalid);
    for (int body : {0, 3})
        applyTattoos(skin, body, code(1));
    applyTattoos(skin, 1, code(20, 2));
    check(
        std::all_of(pixels.begin(), pixels.end(),
                    [](Color c) { return c.r == base.r && c.g == base.g && c.b == base.b && c.a == base.a; }),
        "invalid input");
    for (int id = 1; id <= 32; ++id) {
        auto& centre = pixels[852 * side + 779];
        centre = base;
        applyTattoos(skin, 1, code(20, id));
        const int alpha = id == 1 ? 255 : id == 3 ? 128 : id <= 4 ? 0 : 30 + id * 6;
        check(centre.r == int(220 - 0.88 * alpha * 204 / 255 + 0.5), "atlas cell " + std::to_string(id));
    }
    auto measure = [&](std::string design) {
        std::fill(pixels.begin(), pixels.end(), base);
        applyTattoos(skin, 1, design);
        Bounds b;
        for (int i = 0; i < side * side; ++i) {
            if (pixels[i].r == base.r) continue;
            ++b.count;
            b.x += i % side;
            b.y += i / side;
        }
        check(b.count > 0, "missing design " + design);
        b.x /= b.count;
        b.y /= b.count;
        return b;
    };
    const auto top = measure(code(20, 4)), right = measure(code(20, 4, 2, 5, 6));
    check(top.y < 820 && right.x > 810, "clockwise rotation");
    const auto a = measure(code(20, 1, 1, 1, 0, 0, 0)), b = measure(code(20, 1, 1, 1, 0, 16, 16));
    check(a.x < b.x && a.y < b.y && measure(code(20, 1, 1, 9)).count > 5 * a.count, "size or offset");
    const auto first = code(11, 1, 4, 9), second = code(12, 1, 5, 9);
    measure(first + second);
    const auto ordered = pixels;
    measure(first);
    applyTattoos(skin, 1, second);
    const auto matches = [&] {
        return std::memcmp(ordered.data(), pixels.data(), pixels.size() * sizeof(Color)) == 0;
    };
    check(matches(), "overlay sequence");
    measure(second + first);
    check(!matches(), "overlay order ignored");
}

// Time only CPU embedding on fresh copies. Decoding the skin and copying it are outside the interval.
void benchmark(int body, const char* path, int region) {
    auto skin = LoadImage(path);
    check(skin.data && skin.width == side && skin.height == side, path);
    auto copy = ImageCopy(skin);
    const auto bytes = GetPixelDataSize(side, side, skin.format);
    std::string all;
    for (int i = 1; i <= 48; ++i)
        all += code(i, (i - 1) % 32 + 1, (i - 1) % 8 + 1, 5, i % 24);
    auto median = [&](const std::string& value) {
        std::array<double, 21> samples;
        for (auto& sample : samples) {
            std::memcpy(copy.data, skin.data, bytes);
            const auto start = std::chrono::steady_clock::now();
            applyTattoos(copy, body, value);
            sample =
                std::chrono::duration<double, std::micro>(std::chrono::steady_clock::now() - start).count();
        }
        check(std::memcmp(copy.data, skin.data, bytes) != 0, "unchanged skin");
        std::sort(samples.begin(), samples.end());
        return samples[samples.size() / 2];
    };
    const auto one = median(code(region));
    const auto full = median(all);
    std::printf("%s: region %d %.1f us, 48 designs %.2f ms (median of 21)\n", path, region, one, full / 1000);
    UnloadImage(copy);
    UnloadImage(skin);
}
} // namespace

int main(int argc, char** argv) {
    SetTraceLogLevel(LOG_ERROR);
    if (argc == 2 && std::string_view(argv[1]) == "--fixture") {
        makeAtlas();
        for (int body : {1, 2})
            coverage(body);
        palette();
        controls();
        std::puts("96 UV regions, seams, 32 cells, 8 dyes, controls and layer order passed");
    } else {
        benchmark(1, "assets/characters/male11.jpg", 29);
        benchmark(1, "assets/characters/male31.jpg", 29);
        benchmark(2, "assets/characters/female11.jpg", 29);
        benchmark(2, "assets/characters/female31.jpg", 29);
        benchmark(1, "assets/characters/layers-male11.jpg", 47);
        benchmark(1, "assets/characters/layers-male31.jpg", 47);
        benchmark(2, "assets/characters/layers-female11.jpg", 47);
        benchmark(2, "assets/characters/layers-female31.jpg", 47);
    }
}
