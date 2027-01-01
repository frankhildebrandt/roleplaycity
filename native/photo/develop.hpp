#pragma once

#include "photo.hpp"

#include <array>

namespace rpc::photo {
using Tint = std::array<float, 3>;

// What a filter does to a finished photo. Every default leaves the picture alone.
// "gain" and the lamp move the midtones and keep black and white in place. "gel" dims like coloured glass.
// "shadows" and "lights" add colour to dark and bright tones, like the moods of the game in film.fs.
struct Look {
    float exposure{}, mono{}, saturation{}, contrast{}, fade{};
    float glow{}, threshold{0.6f}, haze{}, lamp{}, shade{};
    Tint gain{1, 1, 1}, gel{1, 1, 1}, weights{0.299f, 0.587f, 0.114f}, shadows{}, lights{};
    Tint bloom{1, 1, 1}, air{1, 1, 1}, sun{1, 1, 1};
};

// The sliders run from -1 to 1 and the strength of the look from 0 to 1. An angle of zero lights the picture
// from the top and grows clockwise, in radians.
struct Recipe {
    Look look;
    float strength{}, angle{};
    float brightness{}, contrast{}, warmth{}, saturation{};

    bool neutral() const;
};

// Change a picture of three bytes per pixel in place. All distances are shares of the picture, so a small
// copy shows what the full size will look like.
void develop(Frame& frame, const Recipe& recipe, int threads);
} // namespace rpc::photo
