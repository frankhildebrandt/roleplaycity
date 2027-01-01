#pragma once

#include <raylib.h>
#include <algorithm>
#include <cmath>
#include <cstdint>

namespace rpc {
inline Color color(uint32_t argb) {
    return {static_cast<unsigned char>(argb >> 16), static_cast<unsigned char>(argb >> 8),
            static_cast<unsigned char>(argb), static_cast<unsigned char>(argb >> 24 ? argb >> 24 : 255)};
}

// Colours in scripts hold display values. Light adds up in linear ones.
inline Vector3 linear(Color color) {
    const auto channel = [](unsigned char value) { return std::pow(value / 255.0f, 2.2f); };
    return {channel(color.r), channel(color.g), channel(color.b)};
}

// Eyes and cameras adapt to warm lamps and see their light much paler than it is.
inline Vector3 adapted(Vector3 light) {
    const float grey = 0.3f * light.x + 0.6f * light.y + 0.1f * light.z;
    const auto mix = [grey](float channel) { return std::lerp(channel, grey, 0.55f); };
    return {mix(light.x), mix(light.y), mix(light.z)};
}

// The full colour of adapted light.
inline Vector3 vivid(Vector3 light) {
    const float grey = 0.3f * light.x + 0.6f * light.y + 0.1f * light.z;
    const auto part = [grey](float channel) { return std::max((channel - 0.55f * grey) / 0.45f, 0.0f); };
    return {part(light.x), part(light.y), part(light.z)};
}
} // namespace rpc
