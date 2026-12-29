#pragma once

namespace rpc {
// The player's choice of light effects. With everything off, surfaces write display values straight away.
struct FilmSettings {
    bool hdr = false;      // collect light in the scene and develop the picture once at the end
    bool bloom = false;    // spread very bright light, needs hdr
    bool grading = false;  // tint the finished picture with the mood of time, weather and place, needs hdr
    bool shafts = false;   // light cones in moist air, needs hdr
    bool emission = false; // signs, displays and lamp shades glow at dusk
    bool polish = false;   // highlights on dry surfaces

    bool fineBloom = false;
    bool fineShafts = false;

    // The three effects of the film have nothing to work on without the light of the scene.
    FilmSettings resolved() const {
        return {hdr, hdr && bloom, hdr && grading, hdr && shafts, emission, polish,
                hdr && bloom && fineBloom, hdr && shafts && fineShafts};
    }
    bool operator==(const FilmSettings&) const = default;
};
} // namespace rpc
