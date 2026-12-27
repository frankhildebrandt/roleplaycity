#pragma once

#include <array>
#include <cstdint>
#include <cstring>
#include <stdexcept>
#include <string_view>

namespace rpc {
constexpr int sampleRate = 48000;
constexpr int frameSamples = sampleRate / 50;
using Frame = std::array<int16_t, frameSamples>;

inline Frame readFrame(std::string_view pcm) {
    if (pcm.size() != sizeof(Frame)) {
        throw std::invalid_argument("Expected one 20 ms mono PCM frame");
    }
    Frame samples;
    std::memcpy(samples.data(), pcm.data(), pcm.size());
    return samples;
}
} // namespace rpc
