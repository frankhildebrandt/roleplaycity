#pragma once

#include <raylib.h>
#include <raymath.h>

#include <algorithm>
#include <cmath>
#include <map>
#include <span>
#include <utility>

namespace rpc {
// A lamp in the open that is too far away to light anything on the screen.
struct DistantLamp {
    Vector3 position, light;
};

// The lamps of one part of a town as a single glow in the air. Mirrors two vectors in shaders/shafts.fs.
struct Quarter {
    Vector3 center;
    float radius;
    Vector3 light;
    float lamps;
};
static_assert(sizeof(Quarter) == 32);

using Quarters = std::map<std::pair<int, int>, Quarter>;

// Group the lamps on a wide grid. Every quarter lies where its lamps are and is as wide as they spread.
inline Quarters quartersOf(std::span<const DistantLamp> lamps) {
    constexpr float width = 256, least = 60;
    const auto cellOf = [](const DistantLamp& lamp) {
        return std::pair{int(std::floor(lamp.position.x / width)), int(std::floor(lamp.position.z / width))};
    };
    Quarters quarters;
    for (const auto& lamp : lamps) {
        auto& quarter = quarters[cellOf(lamp)];
        quarter.center = quarter.center + lamp.position;
        quarter.light = quarter.light + lamp.light;
        ++quarter.lamps;
    }
    for (auto& [cell, quarter] : quarters) {
        quarter.center = quarter.center / quarter.lamps;
        quarter.radius = least;
    }
    for (const auto& lamp : lamps) {
        auto& quarter = quarters[cellOf(lamp)];
        quarter.radius = std::max(quarter.radius, 0.8f * Vector3Distance(lamp.position, quarter.center));
    }
    return quarters;
}

// Move the shown quarters a share of the way to the wanted ones, so lamps that stream in and out leave no jump.
inline void approach(Quarters& shown, const Quarters& wanted, float share) {
    if (shown.empty()) shown = wanted;
    for (const auto& [cell, target] : wanted) {
        auto& quarter = shown.try_emplace(cell, Quarter{target.center, target.radius, {}, 0}).first->second;
        quarter.center = Vector3Lerp(quarter.center, target.center, share);
        quarter.radius = std::lerp(quarter.radius, target.radius, share);
        quarter.light = Vector3Lerp(quarter.light, target.light, share);
        quarter.lamps = std::lerp(quarter.lamps, target.lamps, share);
    }
    std::erase_if(shown, [&](auto& entry) {
        if (wanted.contains(entry.first)) return false;
        entry.second.light = entry.second.light * (1 - share);
        entry.second.lamps *= 1 - share;
        return entry.second.lamps < 0.05f;
    });
}
} // namespace rpc
