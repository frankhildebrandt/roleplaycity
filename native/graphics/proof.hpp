#pragma once

#include <raylib.h>

namespace rpc {
// How a photograph is developed, chosen by Lua for one frame. Lengths are shares of the height of the photograph.
struct Proof {
    Vector3 balance{1, 1, 1}; // red, green and blue of the white balance times the exposure
    float vignette = 0;
    Vector2 frame{1, 1};      // share of the canvas that the photograph covers
    Vector2 shift{};          // of this raster, as a share of the canvas
    float grain = 0;
    float peaking = 0;        // strength of the coloured edges that mark what is sharp, zero on a photograph
};

// Which raster of a photograph this frame belongs to and how much it counts there. One starts the raster again.
struct Plate {
    int raster = 0;
    float share = 1;
};
} // namespace rpc
