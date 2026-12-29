// Offline texture compiler. It uses the same stb headers as the client.
#define STB_IMAGE_IMPLEMENTATION
#define STBI_ONLY_PNG
#include <stb_image.h>
#define STB_IMAGE_RESIZE_IMPLEMENTATION
#include <stb_image_resize2.h>
#define STB_IMAGE_WRITE_IMPLEMENTATION
#include <stb_image_write.h>

#include <algorithm>
#include <array>
#include <fstream>
#include <string>
#include <vector>

namespace {
// Feather towards the lining strictly inside the allowed texture islands.
void feather(unsigned char* rgb, int width, int height, const std::vector<bool>& used,
             const std::array<unsigned char, 3>& tint) {
    constexpr int radius = 48;
    std::vector<int> distance(used.size(), radius);
    for (int i = 0; i < width * height; ++i) {
        if (!used[i]) distance[i] = 0;
        if (i % width) distance[i] = std::min(distance[i], distance[i - 1] + 1);
        if (i >= width) distance[i] = std::min(distance[i], distance[i - width] + 1);
    }
    for (int i = width * height - 1; i >= 0; --i) {
        if (i % width < width - 1) distance[i] = std::min(distance[i], distance[i + 1] + 1);
        if (i < width * (height - 1)) distance[i] = std::min(distance[i], distance[i + width] + 1);
        if (distance[i] == 0 || distance[i] == radius) continue;
        const float u = float(distance[i]) / radius;
        const float mix = u * u * (3 - 2 * u);
        for (int c = 0; c < 3; ++c) {
            auto& channel = rgb[3 * i + c];
            channel = static_cast<unsigned char>(tint[c] + mix * (channel - tint[c]) + 0.5f);
        }
    }
}

// Keep only texels referenced by the exposed skin with room for mip filtering.
bool trim(unsigned char* rgb, int width, int height, const char* path, int sample) {
    std::ifstream stream(path, std::ios::binary);
    if (!stream) return false;
    std::vector<bool> used(width * height);
    std::array<float, 6> face;
    while (stream.read(reinterpret_cast<char*>(face.data()), sizeof(face))) {
        const auto [u1, v1, u2, v2, u3, v3] = face;
        const int left = std::max(0, int(std::min({u1, u2, u3}) * width) - 12);
        const int right = std::min(width, int(std::max({u1, u2, u3}) * width) + 13);
        const int top = std::max(0, int(std::min({v1, v2, v3}) * height) - 12);
        const int bottom = std::min(height, int(std::max({v1, v2, v3}) * height) + 13);
        for (int y = top; y < bottom; ++y)
            for (int x = left; x < right; ++x)
                used[y * width + x] = true;
    }
    // Lined clothing sections use a flat tint from the shoulder. Never reveal the masked source.
    std::array<unsigned char, 3> fill{112, 112, 112};
    if (sample >= 0) {
        const int x = sample % 2048 * width / 2048, y = sample / 2048 * height / 2048;
        if (y >= height || !used[y * width + x]) return false;
        std::copy_n(rgb + 3 * (y * width + x), 3, fill.begin());
    }
    for (int i = 0; i < width * height; ++i)
        if (!used[i]) std::copy(fill.begin(), fill.end(), rgb + 3 * i);
    if (sample >= 0) feather(rgb, width, height, used, fill);
    return stream.eof();
}
} // namespace

int main(int argc, char** argv) {
    if (argc < 4 || argc > 6) return 1;
    const bool alpha = std::string(argv[2]).ends_with(".png");
    const int limit = std::stoi(argv[3]);
    int w, h, channels;
    auto* data = stbi_load(argv[1], &w, &h, &channels, alpha ? 4 : 3);
    if (!data) return 2;
    const int sample = argc == 6 ? std::stoi(argv[5]) : -1;
    if (argc >= 5 && (alpha || !trim(data, w, h, argv[4], sample))) return 3;
    if (const int size = std::max(w, h); size > limit) {
        const int x = w * limit / size, y = h * limit / size;
        auto* resized =
            stbir_resize_uint8_srgb(data, w, h, 0, nullptr, x, y, 0, alpha ? STBIR_RGBA : STBIR_RGB);
        stbi_image_free(data);
        if (!resized) return 4;
        data = resized;
        w = x;
        h = y;
    }
    const int saved =
        alpha ? stbi_write_png(argv[2], w, h, 4, data, 0) : stbi_write_jpg(argv[2], w, h, 3, data, 94);
    stbi_image_free(data);
    return saved ? 0 : 5;
}
