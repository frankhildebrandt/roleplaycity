#pragma once

#include "frustum.hpp"

#include <algorithm>
#include <array>
#include <vector>

namespace rpc {
// A cone of light that moist air makes visible. Mirrors three vectors per beam in shaders/shafts.fs.
struct Beam {
    Vector3 position;
    float range;
    Vector3 direction;
    float edge; // cosine between the axis and the border of the cone
    Vector3 light;
    float haze; // the least moisture this beam shows up in
};
static_assert(sizeof(Beam) == 48);

// Collects the beams of a frame and keeps the nearest ones in view.
class Beams {
  public:
    static constexpr size_t limit = 16;

    void add(const Beam& beam) { submitted.push_back(beam); }

    // Dry air shows no beam. The frustum works relative to the eye. Return how many selected beams count.
    int select(Vector3 eye, const Frustum& view, float moisture, std::array<Beam, limit>& selected) {
        for (auto& beam : submitted)
            beam.light = beam.light * std::max(moisture, beam.haze);
        std::erase_if(submitted, [&](const Beam& beam) {
            if (Vector3LengthSqr(beam.light) < 0.0001f) return true;
            const auto middle = beam.position + beam.direction * (0.5f * beam.range) - eye;
            return !view.contains({middle, 0.75f * beam.range});
        });
        const auto far = [&](const Beam& beam) { return Vector3Distance(beam.position, eye); };
        std::sort(submitted.begin(), submitted.end(),
                  [&](const Beam& a, const Beam& b) { return far(a) < far(b); });
        const auto count = std::min(submitted.size(), limit);
        std::copy_n(submitted.begin(), count, selected.begin());
        submitted.clear();
        return static_cast<int>(count);
    }

  private:
    std::vector<Beam> submitted;
};
} // namespace rpc
