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
} // namespace rpc
