#include "photo/samples.hpp"

#include <cmath>
#include <stdexcept>

namespace {
using rpc::photo::Frame;
using rpc::photo::Samples;

void require(bool ok) {
    if (!ok) throw std::runtime_error("Incorrect spatial sample");
}

// Reconstruct each ray from the projection shift, without assuming the order of the passes.
void capture(int stride, int factor) {
    constexpr int width = 3, height = 2;
    Samples grid(width, height, stride, factor);
    const int side = stride * factor;
    require(grid.count() == side * side);
    bool seen[64]{};
    Frame frame{width, height, {}};
    require(!grid.add(frame));
    frame.pixels.resize(width * height * 4);
    require(!grid.add({height, width, frame.pixels}));
    for (int pass = 0; pass < grid.count(); ++pass) {
        require(!grid.complete() && grid.take().pixels.empty());
        const auto [dx, dy] = grid.shift();
        const float u = (dx * width + 1) * side / 2;
        const float v = (1 - dy * height) * side / 2;
        require(u >= 0 && u < side && v >= 0 && v < side);
        const int x = int(u), y = int(v);
        require(std::abs(u - x - 0.5f) < 1e-5f && std::abs(v - y - 0.5f) < 1e-5f);
        require(!seen[y * side + x]);
        seen[y * side + x] = true;
        for (int i = 0; i < width * height; ++i) {
            frame.pixels[i * 4] = uint8_t(20 * (i % width * stride + x / factor));
            frame.pixels[i * 4 + 1] = uint8_t(20 * (i / width * stride + y / factor));
            frame.pixels[i * 4 + 2] = factor == 1 || x % 2 ? 255 : 0;
        }
        require(grid.add(frame));
    }
    require(grid.complete() && !grid.add(frame));
    const auto image = grid.take();
    require(image.width == width * stride && image.height == height * stride);
    for (int i = 0; i < image.width * image.height; ++i) {
        require(image.pixels.at(4 * i) == i % image.width * 20);
        require(image.pixels.at(4 * i + 1) == i / image.width * 20);
        require(image.pixels.at(4 * i + 2) == (factor == 1 ? 255 : 188));
        require(image.pixels.at(4 * i + 3) == 255);
    }
}

void reject(int width, int height, int stride, int factor) {
    try {
        Samples invalid(width, height, stride, factor);
    } catch (const std::invalid_argument&) {
        return;
    }
    throw std::runtime_error("Accepted invalid photo size");
}
} // namespace

int main() {
    for (int stride : {1, 2})
        for (int factor : {1, 2, 4})
            capture(stride, factor);
    reject(0, 1, 1, 1);
    reject(1, -1, 1, 1);
    reject(3841, 1, 1, 1);
    reject(1, 2161, 1, 1);
    reject(1, 1, 3, 1);
    reject(1, 1, 1, 3);
}
