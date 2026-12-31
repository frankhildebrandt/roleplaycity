#include "samples.hpp"

#include <cmath>
#include <stdexcept>

namespace rpc::photo {
namespace {
// 16 samples of 12-bit linear light fit in one unsigned short, even at full white.
struct Light {
    uint16_t linear[256];
    uint8_t srgb[4096];

    Light() {
        for (int i = 0; i < 256; ++i) {
            double x = i / 255.0;
            linear[i] =
                uint16_t(std::lround(4095 * (x <= 0.04045 ? x / 12.92 : std::pow((x + 0.055) / 1.055, 2.4))));
        }
        for (int i = 0; i < 4096; ++i) {
            double x = i / 4095.0;
            srgb[i] = uint8_t(
                std::lround(255 * (x <= 0.0031308 ? 12.92 * x : 1.055 * std::pow(x, 1 / 2.4) - 0.055)));
        }
    }
};
const Light light;
} // namespace

Samples::Samples(int w, int h, int step, int scale) : width(w), height(h), stride(step), factor(scale) {
    if (w < 1 || h < 1 || w > 3840 || h > 2160 || (step != 1 && step != 2) ||
        (scale != 1 && scale != 2 && scale != 4))
        throw std::invalid_argument("Invalid photo grid");
    image.width = w * step;
    image.height = h * step;
    image.pixels.resize(size_t(image.width) * image.height * 4);
    if (scale > 1) sums.resize(size_t(w) * h);
}

// Position the ray at each subpixel centre. Screen rows run down, clip-space Y runs up.
std::pair<float, float> Samples::shift() const {
    const int phase = index / (factor * factor);
    const int x = phase % stride * factor + index % factor;
    const int y = phase / stride * factor + index / factor % factor;
    const float pitch = 1.0f / (factor * stride);
    return {((2 * x + 1) * pitch - 1) / width, (1 - (2 * y + 1) * pitch) / height};
}

bool Samples::add(const Frame& frame) {
    if (complete() || frame.width != width || frame.height != height ||
        frame.pixels.size() != size_t(width) * height * 4)
        return false;
    const int n = factor * factor;
    const int phase = index / n;
    const bool resolve = ++index % n == 0;
    const auto* src = frame.pixels.data();
    for (int y = 0; y < height; ++y) {
        const int row = (y * stride + phase / stride) * image.width + phase % stride;
        for (int x = 0; x < width; ++x, src += 4) {
            auto* dst = image.pixels.data() + (row + x * stride) * 4;
            if (n == 1) {
                for (int c = 0; c < 3; ++c)
                    dst[c] = src[c];
            } else {
                auto& sum = sums[y * width + x];
                for (int c = 0; c < 3; ++c)
                    sum[c] += light.linear[src[c]];
                if (!resolve) continue;
                for (int c = 0; c < 3; ++c)
                    dst[c] = light.srgb[(sum[c] + n / 2) / n];
                sum = {};
            }
            dst[3] = 255;
        }
    }
    return true;
}
} // namespace rpc::photo
