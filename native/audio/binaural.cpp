#include "binaural.hpp"

#include <algorithm>
#include <cmath>
#include <cstdio>
#include <fstream>
#include <numbers>
#include <vector>

namespace {
constexpr int columns = 37, rows = 14;
constexpr double degrees = 180.0 / std::numbers::pi;

// The asset has one signed, little-endian stereo impulse per direction.
std::vector<float> readBank(size_t length) {
    std::ifstream file("assets/sounds/kemar.bin", std::ios::binary);
    char header[8];
    if (!file.read(header, sizeof(header)) || std::string_view(header, sizeof(header)) != "KEMAR48\n")
        return {};
    std::vector<unsigned char> data(2 * length);
    if (!file.read(reinterpret_cast<char*>(data.data()), data.size()) || file.peek() != EOF) return {};
    std::vector<float> bank(length);
    for (size_t i = 0; i < length; ++i) {
        const auto sample = static_cast<int16_t>(data[2 * i] | data[2 * i + 1] << 8);
        bank[i] = sample * (0.85f / 32768);
    }
    return bank;
}
} // namespace

namespace rpc {
const std::vector<float>& Binaural::bank() {
    static const auto filters = readBank(columns * rows * 2 * taps);
    return filters;
}

std::unique_ptr<Binaural> Binaural::open() {
    return bank().empty() ? nullptr : std::make_unique<Binaural>();
}

// Interpolate the four neighbouring measurements. Mirror the ears to the left of the listener.
Binaural::Filter Binaural::response(double azimuth, double elevation) {
    const float x = static_cast<float>(std::min(columns - 1.0, std::abs(azimuth) * degrees / 5));
    const float y = static_cast<float>((std::clamp(elevation * degrees, -40.0, 90.0) + 40) / 10);
    const int col = std::min(static_cast<int>(x), columns - 2);
    const int row = std::min(static_cast<int>(y), rows - 2);
    const float u = x - col, v = y - row;
    Filter filter;
    const auto* low = bank().data() + (row * columns + col) * filter.size();
    const auto* high = low + columns * filter.size();
    for (size_t i = 0; i < filter.size(); ++i) {
        const float a = std::lerp(low[i], low[i + filter.size()], u);
        const float b = std::lerp(high[i], high[i + filter.size()], u);
        filter[i ^ static_cast<size_t>(azimuth < 0)] = std::lerp(a, b, v);
    }
    return filter;
}

// Blend input contributions over 5 ms when the listener turns. Carry the entire tail across packets.
std::string Binaural::render(std::string_view pcm, float gain, double azimuth, double elevation) {
    if (!std::isfinite(gain) || !std::isfinite(azimuth) || !std::isfinite(elevation))
        throw std::invalid_argument("Invalid voice position");
    const auto mono = readFrame(pcm);
    gain = std::clamp(gain, 0.0f, 1.0f);
    const auto next = response(azimuth, elevation);
    std::array<float, 2 * (frameSamples + taps - 1)> mix{};
    std::copy(tail.begin(), tail.end(), mix.begin());
    size_t i = 0;
    if (started && (current != next || volume != gain)) {
        constexpr size_t fade = sampleRate / 200;
        for (; i < fade; ++i) {
            const float blend = static_cast<float>(i + 1) / fade;
            const float a = mono[i] * volume * (1 - blend), b = mono[i] * gain * blend;
            for (size_t j = 0; j < next.size(); ++j)
                mix[i * 2 + j] += a * current[j] + b * next[j];
        }
    }
    for (; i < mono.size(); ++i) {
        const float sample = mono[i] * gain;
        for (size_t j = 0; j < next.size(); ++j)
            mix[i * 2 + j] += sample * next[j];
    }
    std::array<int16_t, 2 * frameSamples> stereo;
    for (size_t j = 0; j < stereo.size(); ++j)
        stereo[j] = static_cast<int16_t>(std::clamp(mix[j], -32768.0f, 32767.0f));
    std::copy(mix.begin() + stereo.size(), mix.end(), tail.begin());
    current = next;
    volume = gain;
    started = true;
    return {reinterpret_cast<const char*>(stereo.data()), sizeof(stereo)};
}
} // namespace rpc
