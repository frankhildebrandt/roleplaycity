#include "tone.hpp"

#include <algorithm>
#include <cmath>
#include <numbers>

namespace rpc {
namespace {
constexpr float butterworth = 0.7071f;
constexpr size_t step = frameSamples / 4;

// 16 kHz in the open down to 500 Hz behind several walls. Equal steps sound equally muffled.
float cutoff(float muffle) {
    return 16000 * std::pow(500.0f / 16000, muffle);
}

// The speech band of a device, its presence peak and how hard its small driver is pushed.
struct Band {
    float low, high, soften, centre, lift, drive, level;
};
constexpr Band phoneBand{300, 3500, 4200, 1900, 4, 2.2f, 0.6f};
constexpr Band radioBand{480, 2700, 3200, 1500, 6, 4.5f, 0.42f};
constexpr Band speakerBand{220, 5500, 6500, 2200, 3, 1.8f, 0.68f};

// Even out loud and quiet syllables like a small loudspeaker. Full scale stays below full scale.
float squeeze(float sample, float drive, float level) {
    return std::tanh(sample / 32768 * drive) * level * 32768;
}
} // namespace

float Tone::Stage::process(float x) {
    const float y = b0 * x + z1;
    z1 = b1 * x - a1 * y + z2;
    z2 = b2 * x - a2 * y;
    return y;
}

void Tone::Stage::pass(bool high, float frequency, float q) {
    const float w = 2 * std::numbers::pi_v<float> * frequency / sampleRate;
    const float c = std::cos(w), alpha = std::sin(w) / (2 * q), scale = 1 / (1 + alpha);
    b1 = (high ? -(1 + c) : 1 - c) * scale;
    b0 = b2 = std::abs(b1) / 2;
    a1 = -2 * c * scale;
    a2 = (1 - alpha) * scale;
}

void Tone::Stage::peak(float frequency, float q, float decibels) {
    const float gain = std::pow(10.0f, decibels / 40);
    const float w = 2 * std::numbers::pi_v<float> * frequency / sampleRate;
    const float c = std::cos(w), alpha = std::sin(w) / (2 * q), scale = 1 / (1 + alpha / gain);
    b0 = (1 + alpha * gain) * scale;
    b1 = a1 = -2 * c * scale;
    b2 = (1 - alpha * gain) * scale;
    a2 = (1 - alpha / gain) * scale;
}

void Tone::Chain::open(Kind next, float amount) {
    *this = {};
    kind = next;
    muffle = amount;
    if (kind == Kind::room) return;
    const auto& band = kind == Kind::radio ? radioBand : kind == Kind::phone ? phoneBand : speakerBand;
    for (int i = 0; i < 2; ++i) {
        stages[i].pass(true, band.low, butterworth);
        stages[4 + i].pass(false, band.high, butterworth);
    }
    stages[2].peak(band.centre, 0.9f, band.lift);
    stages[3].pass(false, band.soften, butterworth);
    drive = band.drive;
    level = band.level;
}

// Glide to the next obstruction in 5 ms steps. A door that opens takes about 80 ms to clear the voice.
void Tone::Chain::process(std::span<float> samples, float target) {
    if (kind == Kind::room) {
        if (clear() && target == 0) return;
        for (size_t start = 0; start < samples.size(); start += step) {
            muffle += std::clamp(target - muffle, -0.06f, 0.06f);
            stages[0].pass(false, cutoff(muffle), butterworth);
            for (auto& sample : samples.subspan(start, step))
                sample = stages[0].process(sample);
        }
        return;
    }
    for (auto& sample : samples) {
        for (int i = 0; i < 3; ++i)
            sample = stages[i].process(sample);
        sample = squeeze(sample, drive, level);
        for (int i = 3; i < 6; ++i)
            sample = stages[i].process(sample);
    }
}

// Crossfade over 5 ms when the voice moves to another device or a wall first appears or finally disappears.
std::string Tone::render(std::string_view pcm, std::string_view name, float muffle) {
    const auto kind = name == "phone"     ? Kind::phone
                      : name == "radio"   ? Kind::radio
                      : name == "speaker" ? Kind::speaker
                                          : Kind::room;
    if (kind == Kind::room && name != "room") throw std::invalid_argument("Unknown voice tone");
    if (!std::isfinite(muffle)) throw std::invalid_argument("Invalid voice muffling");
    muffle = kind == Kind::room ? std::clamp(muffle, 0.0f, 1.0f) : 0;
    const auto mono = readFrame(pcm);
    std::array<float, frameSamples> wet, previous;
    std::copy(mono.begin(), mono.end(), wet.begin());
    if (!started) current.open(kind, muffle);
    const bool settled = kind == Kind::room && muffle == 0 && !current.clear() && current.muffle < 0.001f;
    const bool engaged = kind == Kind::room && muffle > 0 && current.clear();
    if (started && (current.kind != kind || settled || engaged)) {
        previous = wet;
        current.process(previous, current.muffle);
        current.open(kind, engaged ? 0 : muffle);
        current.process(wet, muffle);
        for (size_t i = 0; i < step; ++i)
            wet[i] = std::lerp(previous[i], wet[i], static_cast<float>(i + 1) / step);
    } else {
        current.process(wet, muffle);
    }
    started = true;
    Frame result;
    std::transform(wet.begin(), wet.end(), result.begin(), [](float sample) {
        return static_cast<int16_t>(std::clamp(sample, -32768.0f, 32767.0f));
    });
    return {reinterpret_cast<const char*>(result.data()), sizeof(result)};
}
} // namespace rpc
