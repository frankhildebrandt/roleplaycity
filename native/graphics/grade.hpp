#pragma once

#include <raylib.h>

namespace rpc {
// The colour mood of the finished picture, chosen by Lua. All zero leaves the picture as it is.
struct Grade {
    Vector3 shadows{}; // added to dark tones
    float saturation = 0;
    Vector3 lights{}; // added to bright tones
    float contrast = 0;
    float exposure = 0;
};

// How bright light spreads over its surroundings. By default a sunlit wall stays below the threshold.
struct Glow {
    float strength = 0.14f;
    float threshold = 3.2f;
};

struct Look {
    Grade grade;
    Glow glow;
};
} // namespace rpc
