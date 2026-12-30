#pragma once

namespace rpc {
// The player's choice of light effects. With everything off, surfaces write display values straight away.
struct FilmSettings {
    bool hdr = false;          // collect light in the scene and develop the picture once at the end
    bool bloom = false;        // spread very bright light, needs hdr
    bool grading = false;      // tint the finished picture with the mood of time, weather and place, needs hdr
    bool shafts = false;       // light cones in moist air, needs hdr
    bool emission = false;     // signs, displays and lamp shades glow at dusk
    bool polish = false;       // highlights on dry surfaces
    bool occlusion = false;    // less light from the surroundings in corners and folds, needs hdr
    bool clouds = false;       // the clouds in the sky cast shadows
    bool scatter = false;      // light spreads inside skin
    bool bounce = false;       // coloured surfaces light their neighbours, needs hdr
    bool mirrors = false;      // smooth surfaces mirror what the last frame showed, needs hdr
    bool skyline = false;      // lamps of distant towns and the glow above them, needs hdr
    bool steam = false;        // clouds above chimneys and drains, needs hdr
    bool iris = false;         // the exposure follows the brightness of the picture with a delay, needs hdr
    bool billows = false;      // clouds have height and light inside, needs hdr
    bool sunrays = false;      // the sun shines through moist air between shadows, needs hdr
    bool relief = false;       // stones and joints have depth close to the camera
    bool tracks = false;       // footprints and tyre marks stay on the ground for a while, needs hdr
    bool chipped = false;      // edges of stone are worn and chipped, needs hdr

    bool penumbra = false;     // sun shadows get softer away from what casts them
    bool windows = false;      // lit windows light the pavement, cars and people in front of them

    bool daylight = false;     // the sky lights rooms through their clear panes

    bool raindrops = false;    // rain leaves drops on clear panes
    bool folds = false;        // cloth gathers where a figure bends its joints

    bool highlights = false;   // lamps and glints go beyond white on a display that can show it, needs hdr

    bool fineBloom = false;    // start the bloom at half the size of the scene
    bool fineShafts = false;   // light cones at the full size of the scene

    // The effects of the film have nothing to work on without the light of the scene.
    FilmSettings resolved() const {
        return {hdr, hdr && bloom, hdr && grading, hdr && shafts, emission, polish, hdr && occlusion, clouds,
                scatter, hdr && bounce, hdr && mirrors, hdr && skyline, hdr && steam, hdr && iris, hdr && billows,
                hdr && sunrays, relief, hdr && tracks, hdr && chipped, penumbra, windows, daylight, raindrops, folds,
                hdr && highlights, hdr && bloom && fineBloom, hdr && shafts && fineShafts};
    }
    // Share of the sun that a thick cloud takes away.
    float cloudShade() const { return clouds ? 0.74f : 0.0f; }
    // Seen from the ground the sun is about 0.0093 as wide as it is far. A little more shows as softness in the picture.
    float sunWidth() const { return penumbra ? 0.020f : 0.0f; }
    bool operator==(const FilmSettings&) const = default;
};
} // namespace rpc
