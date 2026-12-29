#pragma once

#include <raylib.h>

#include <algorithm>
#include <cmath>
#include <map>
#include <span>
#include <tuple>

namespace rpc {
// A place that gives off steam or smoke, such as a chimney. Mirrors two vectors in shaders/steam.vs.
struct Plume {
    Vector3 position;
    float size; // width of the opening in metres
    Vector3 color;
    float power; // cover of a fresh puff, one hides what is behind it
};
static_assert(sizeof(Plume) == 32);

using Plumes = std::map<std::tuple<float, float, float>, Plume>;

inline Plumes plumesAt(std::span<const Plume> sources) {
    Plumes plumes;
    for (const auto& plume : sources)
        plumes.insert_or_assign({plume.position.x, plume.position.y, plume.position.z}, plume);
    return plumes;
}

// Move the shown plumes by this much power towards the wanted ones, so sources that stream in and out leave no jump.
inline void approach(Plumes& shown, const Plumes& wanted, float step) {
    for (const auto& [place, target] : wanted) {
        auto [entry, added] = shown.try_emplace(place, target);
        auto& plume = entry->second;
        const float from = added ? 0 : plume.power;
        plume = target;
        plume.power = std::clamp(target.power, from - step, from + step);
    }
    std::erase_if(shown, [&](auto& entry) {
        if (wanted.contains(entry.first)) return false;
        return (entry.second.power -= step) <= 0;
    });
}
} // namespace rpc
