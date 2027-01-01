#include "develop.hpp"

#include <external/stb_image_resize2.h>

#include <algorithm>
#include <cmath>
#include <future>
#include <stdexcept>

namespace rpc::photo {
namespace {
constexpr Tint luminance{0.299f, 0.587f, 0.114f};

float mix(float a, float b, float t) {
    return a + (b - a) * t;
}

float smooth(float t) {
    t = std::clamp(t, 0.0f, 1.0f);
    return t * t * (3 - 2 * t);
}

float dot(const Tint& a, const Tint& b) {
    return a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
}

// Multiply the odds of light against dark. Black, white and the order of the tones in between survive any
// gain.
float lift(float light, float gain) {
    return gain * light / (1 + (gain - 1) * light);
}

float screen(float light, float added) {
    return 1 - (1 - light) * (1 - added);
}

struct Curves {
    static constexpr int steps = 4096;
    float linear[256], display[steps + 2];

    Curves() {
        for (int i = 0; i < 256; ++i) {
            const double x = i / 255.0;
            linear[i] = float(x <= 0.04045 ? x / 12.92 : std::pow((x + 0.055) / 1.055, 2.4));
        }
        for (int i = 0; i < steps + 2; ++i) {
            const double x = double(i) / steps;
            display[i] = float(x <= 0.0031308 ? 12.92 * x : 1.055 * std::pow(x, 1 / 2.4) - 0.055);
        }
    }

    float show(float light) const {
        const float x = std::clamp(light, 0.0f, 1.0f) * steps;
        const int i = int(x);
        return mix(display[i], display[i + 1], x - i);
    }
};
const Curves curves;

// Light that spills over bright things, kept small and blurred so that its reach follows the picture size.
class Glow {
    static constexpr int longSide = 320;
    int width{}, height{};
    float mean{};
    std::vector<float> light;

    // Average each line of values in place. Beyond the ends the outer value goes on.
    void blur(size_t first, int count, size_t step, int radius) {
        std::vector<float> line(count);
        const auto at = [&](int i) { return light[first + std::clamp(i, 0, count - 1) * step]; };
        float sum = 0;
        for (int i = -radius; i <= radius; ++i)
            sum += at(i);
        for (int i = 0; i < count; ++i) {
            line[i] = sum / (2 * radius + 1);
            sum += at(i + radius + 1) - at(i - radius);
        }
        for (int i = 0; i < count; ++i)
            light[first + i * step] = line[i];
    }

  public:
    Glow() = default;

    Glow(const Frame& frame, const Tint& gain, float threshold) {
        const float scale = float(longSide) / std::max(frame.width, frame.height);
        width = std::max(2, int(std::lround(frame.width * scale)));
        height = std::max(2, int(std::lround(frame.height * scale)));
        std::vector<uint8_t> small(size_t(width) * height * 3);
        if (!stbir_resize_uint8_srgb(frame.pixels.data(), frame.width, frame.height, 0, small.data(), width,
                                     height, 0, STBIR_RGB))
            throw std::runtime_error("Cannot reduce the photo");
        light.resize(small.size());
        for (size_t i = 0; i < small.size(); i += 3) {
            Tint c;
            for (int k = 0; k < 3; ++k)
                c[k] = lift(curves.linear[small[i + k]], gain[k]);
            mean += dot(c, luminance) / (small.size() / 3);
            const float bright = smooth((curves.show(dot(c, luminance)) - threshold) / (1 - threshold));
            for (int k = 0; k < 3; ++k)
                light[i + k] = c[k] * bright;
        }
        const size_t row = size_t(width) * 3;
        for (int radius : {3, 5, 8}) {
            for (size_t i = 0; i < light.size(); i += row)
                for (int k = 0; k < 3; ++k)
                    blur(i + k, width, 3, radius);
            for (size_t i = 0; i < row; ++i)
                blur(i, height, row, radius);
        }
    }

    // Mist and stray light need light themselves. A night picture shows little of them.
    float veil() const { return std::clamp(mean / 0.18f, 0.08f, 1.0f); }

    Tint at(float u, float v) const {
        const float x = std::clamp(u * width - 0.5f, 0.0f, width - 1.001f);
        const float y = std::clamp(v * height - 0.5f, 0.0f, height - 1.001f);
        const int left = int(x), top = int(y);
        const auto* a = light.data() + (size_t(top) * width + left) * 3;
        const auto* b = a + size_t(width) * 3;
        Tint result;
        for (int k = 0; k < 3; ++k)
            result[k] = mix(mix(a[k], a[k + 3], x - left), mix(b[k], b[k + 3], x - left), y - top);
        return result;
    }
};

// The same tone curve as graded() in film.fs.
Tint graded(Tint color, const Look& look) {
    const float tone = dot(color, luminance), middle = 4 * tone * (1 - tone);
    for (int k = 0; k < 3; ++k)
        color[k] += middle * mix(look.shadows[k], look.lights[k], tone);
    return color;
}

Tint toned(Tint color, float saturation, float contrast) {
    const float tone = dot(color, luminance);
    for (auto& c : color) {
        c = mix(tone, c, 1 + saturation);
        c = mix(c, smooth(c), contrast);
    }
    return color;
}

// Pull a color that is too bright or too dark for one channel towards its own gray, which keeps the hue.
Tint contained(Tint color) {
    const float tone = std::clamp(dot(color, luminance), 0.0f, 1.0f);
    const auto [low, high] = std::minmax({color[0], color[1], color[2]});
    float keep = 1;
    if (high > 1) keep = (1 - tone) / (high - tone);
    if (low < 0) keep = std::min(keep, tone / (tone - low));
    for (auto& c : color)
        c = std::clamp(tone + (c - tone) * keep, 0.0f, 1.0f);
    return color;
}

// Spread the rounding over neighbouring pixels, otherwise a stretched sky shows steps. The margin keeps whole
// values where they are.
float grid(int x, int y) {
    const float n = 0.06711056f * x + 0.00583715f * y;
    const float m = 52.9829189f * (n - std::floor(n));
    return 0.01f + 0.98f * (m - std::floor(m));
}

class Developer {
    const Recipe& recipe;
    const Look& look;
    Tint balance, gel, gain;
    float sunX, sunY, aspect, veil{};
    bool lit;
    Glow glow;

    // The lamp stands just outside the picture. Its light falls off in a circle, the shade grows away from
    // it.
    std::pair<float, float> lamp(float u, float v) const {
        const float x = (2 * u - 1) * aspect, y = 2 * v - 1;
        const float dx = x - sunX * aspect, dy = y - sunY;
        const float size = 2 * std::sqrt(aspect * aspect + 1);
        const float far = smooth(std::sqrt(dx * dx + dy * dy) / size);
        return {look.lamp * (1 - far) * (1 - far), 1 - look.shade * far};
    }

    Tint filtered(Tint light, float u, float v) const {
        const auto [sun, shade] = lit ? lamp(u, v) : std::pair{0.0f, 1.0f};
        const auto spill = look.glow > 0 ? glow.at(u, v) : Tint{};
        for (int k = 0; k < 3; ++k) {
            auto& c = light[k];
            c = lift(c, gain[k] * shade * (1 + 2 * sun * look.sun[k]));
            c = screen(c, look.glow * look.bloom[k] * spill[k]);
            c = mix(c, look.air[k] * veil, look.haze);
            c = screen(c, 0.16f * veil * sun * look.sun[k]) * look.gel[k];
            c = curves.show(c);
        }
        const float gray = dot(light, look.weights);
        for (auto& c : light)
            c = mix(c, gray, look.mono);
        light = toned(graded(light, look), look.saturation, look.contrast);
        for (auto& c : light)
            c = mix(look.fade, 1 - 0.35f * look.fade, c);
        return light;
    }

  public:
    Developer(const Frame& frame, const Recipe& r) : recipe(r), look(r.look) {
        const float light = std::exp2(1.6f * r.brightness), warm = r.warmth;
        balance = {light * std::exp(0.5f * warm), light, light * std::exp(-0.5f * warm)};
        gel = {1 + 0.12f * std::min(warm, 0.0f), 1 - 0.03f * std::abs(warm),
               1 - 0.12f * std::max(warm, 0.0f)};
        for (int k = 0; k < 3; ++k)
            gain[k] = look.gain[k] * std::exp2(look.exposure);
        aspect = float(frame.width) / frame.height;
        const float x = std::sin(r.angle), y = -std::cos(r.angle);
        const float edge = 1.1f / std::max(std::abs(x), std::abs(y));
        sunX = x * edge;
        sunY = y * edge;
        lit = look.lamp > 0 || look.shade > 0;
        if (r.strength > 0) {
            glow = Glow(frame, balance, look.threshold);
            veil = glow.veil();
        }
    }

    void rows(Frame& frame, int first, int last) const {
        for (int y = first; y < last; ++y) {
            auto* pixel = frame.pixels.data() + size_t(y) * frame.width * 3;
            const float v = (y + 0.5f) / frame.height;
            for (int x = 0; x < frame.width; ++x, pixel += 3) {
                Tint light, color;
                for (int k = 0; k < 3; ++k) {
                    light[k] = lift(curves.linear[pixel[k]], balance[k]) * gel[k];
                    color[k] = curves.show(light[k]);
                }
                if (recipe.strength > 0) {
                    const auto look = filtered(light, (x + 0.5f) / frame.width, v);
                    for (int k = 0; k < 3; ++k)
                        color[k] = mix(color[k], look[k], recipe.strength);
                }
                color = contained(toned(color, recipe.saturation, 0.8f * recipe.contrast));
                const float step = grid(x, y);
                for (int k = 0; k < 3; ++k)
                    pixel[k] = uint8_t(std::min(255.0f, 255 * color[k] + step));
            }
        }
    }
};
} // namespace

bool Recipe::neutral() const {
    return strength == 0 && brightness == 0 && contrast == 0 && warmth == 0 && saturation == 0;
}

void develop(Frame& frame, const Recipe& recipe, int threads) {
    if (recipe.neutral()) return;
    const Developer developer(frame, recipe);
    std::vector<std::future<void>> work;
    for (int i = 0; i < threads; ++i)
        work.push_back(std::async(std::launch::async, [&, i] {
            developer.rows(frame, frame.height * i / threads, frame.height * (i + 1) / threads);
        }));
    for (auto& part : work)
        part.get();
}
} // namespace rpc::photo
