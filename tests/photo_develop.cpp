#include "photo/develop.hpp"

#include <external/stb_image_resize2.h>

#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <stdexcept>
#include <string>

namespace {
using namespace rpc::photo;

void require(bool ok, const char* message) {
    if (!ok) throw std::runtime_error(message);
}

// A soft colored picture with a bright disc. The same scene at any size.
Frame scene(int width, int height) {
    Frame frame{width, height, std::vector<uint8_t>(size_t(width) * height * 3)};
    for (int y = 0; y < height; ++y)
        for (int x = 0; x < width; ++x) {
            const float u = (x + 0.5f) / width, v = (y + 0.5f) / height;
            const float sun = std::exp(-90 * ((u - 0.3f) * (u - 0.3f) + (v - 0.3f) * (v - 0.3f)));
            auto* pixel = frame.pixels.data() + (size_t(y) * width + x) * 3;
            pixel[0] = uint8_t(std::lround(255 * std::min(1.0f, 0.8f * u + sun)));
            pixel[1] = uint8_t(std::lround(255 * std::min(1.0f, 0.6f * v + sun)));
            pixel[2] = uint8_t(std::lround(255 * std::min(1.0f, 0.5f - 0.4f * u + sun)));
        }
    return frame;
}

Recipe everything() {
    Recipe recipe;
    recipe.strength = 1;
    recipe.angle = 0.9f;
    recipe.brightness = 0.2f;
    recipe.warmth = 0.3f;
    recipe.look.exposure = -0.5f;
    recipe.look.gain = {1.2f, 1, 0.8f};
    recipe.look.gel = {1, 0.95f, 0.85f};
    recipe.look.shadows = {-0.02f, 0, 0.05f};
    recipe.look.lights = {0.05f, 0.01f, -0.04f};
    recipe.look.contrast = 0.2f;
    recipe.look.fade = 0.05f;
    recipe.look.glow = 0.5f;
    recipe.look.haze = 0.1f;
    recipe.look.lamp = 0.8f;
    recipe.look.shade = 0.4f;
    return recipe;
}

void neutral() {
    const auto original = scene(97, 61);
    auto frame = original;
    Recipe recipe = everything();
    recipe.strength = recipe.brightness = recipe.warmth = 0;
    develop(frame, recipe, 3);
    require(frame.pixels == original.pixels, "A filter without strength changed the photo");
    recipe.look = {};
    recipe.strength = 1;
    develop(frame, recipe, 3);
    require(frame.pixels == original.pixels, "An empty filter changed the photo");
    recipe.brightness = 0.001f;
    develop(frame, recipe, 3);
    for (size_t i = 0; i < frame.pixels.size(); ++i)
        require(std::abs(frame.pixels[i] - original.pixels[i]) <= 1, "A tiny change jumps");
}

void sameAtEverySize() {
    auto large = scene(2560, 1440), small = scene(640, 360);
    develop(large, everything(), 1);
    develop(small, everything(), 4);
    std::vector<uint8_t> reduced(small.pixels.size());
    stbir_resize_uint8_srgb(large.pixels.data(), large.width, large.height, 0, reduced.data(), small.width,
                            small.height, 0, STBIR_RGB);
    for (size_t i = 0; i < reduced.size(); ++i)
        require(std::abs(reduced[i] - small.pixels[i]) <= 3, "Preview and file differ");
}

void sameWithAnyThreads() {
    auto one = scene(641, 359), many = one;
    develop(one, everything(), 1);
    develop(many, everything(), 7);
    require(one.pixels == many.pixels, "The number of threads changes the picture");
}

// Gray steps keep their order and never leave the range, even with every slider at its end.
void limits() {
    for (float brightness : {-1.0f, 1.0f})
        for (float contrast : {-1.0f, 1.0f}) {
            Frame ramp{256, 1, {}};
            for (int i = 0; i < 256; ++i)
                ramp.pixels.insert(ramp.pixels.end(), 3, uint8_t(i));
            Recipe recipe;
            recipe.brightness = brightness;
            recipe.contrast = contrast;
            develop(ramp, recipe, 1);
            for (int i = 1; i < 256; ++i)
                require(ramp.pixels[i * 3] + 1 >= ramp.pixels[i * 3 - 3], "Tones change their order");
            require(ramp.pixels[0] <= 1 && ramp.pixels[255 * 3] >= 254, "Black or white is lost");
        }
}

// The lamp brightens the side it stands on.
void direction() {
    Recipe recipe;
    recipe.strength = recipe.look.lamp = 1;
    recipe.look.shade = 0.5f;
    for (int side : {-1, 1}) {
        Frame gray{160, 90, std::vector<uint8_t>(160 * 90 * 3, 110)};
        recipe.angle = side * 1.5708f;
        develop(gray, recipe, 2);
        const int left = gray.pixels[(45 * 160 + 5) * 3], right = gray.pixels[(45 * 160 + 154) * 3];
        require((right - left) * side > 30, "The light comes from the wrong side");
    }
}
} // namespace

int main() {
    neutral();
    sameAtEverySize();
    sameWithAnyThreads();
    limits();
    direction();
    std::puts("PASS photo filters | neutral, size, threads, limits, direction");
}
