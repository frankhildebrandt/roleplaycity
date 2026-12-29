#pragma once

#include <raylib.h>

namespace rpc {
// How an intoxicated player sees the finished picture, chosen by Lua for a single frame.
struct Trance {
    Vector4 drift{}; // roll in radians, distance to a second image, depth and phase of the ripple
    Vector4 veil{};  // colour fringe, dark rim, mist, added saturation
    Vector4 tone{};  // share of red, green and blue to add, zoom that hides the bent rim
};
} // namespace rpc
