#include "mover_lamps.hpp"

#include <algorithm>
#include <cmath>
#include <functional>
#include <utility>

namespace {
constexpr float fade = 1.0f / 24;

// A shadow counts half at this distance from the viewer.
constexpr float attention = 8;

// A lamp keeps its place until another one is clearly more important. Shadows in faint light are invisible.
constexpr float loyalty = 1.3f, faintest = 0.04f;

bool same(Vector3 a, Vector3 b) {
    return Vector3DistanceSqr(a, b) < 0.0001f;
}

// All lamps together draw about this many figures. In a crowd only the best ones get a place.
constexpr int crowd = 48;

// The widest step that the filter of the shadow takes from a point, in metres.
constexpr float blur = 0.1f;

// Where the share of light falls below this, shaders/mover_shadow.glsl ignores the shadow.
constexpr float dim = 0.05f;

// The share of the light that arrives at a distance, as in shaders/lamps.glsl.
float share(const rpc::MoverLamps::Candidate& lamp, float d2) {
    const float edge = d2 / (lamp.reach * lamp.reach);
    return edge >= 1 ? 0 : (1 - edge * edge) * (1 - edge * edge) / (1 + d2 * lamp.core);
}

float rangeOf(const rpc::MoverLamps::Candidate& lamp) {
    float low = 0, high = lamp.reach;
    for (int i = 0; i < 12; ++i) {
        const float middle = (low + high) / 2;
        (share(lamp, middle * middle) > dim ? low : high) = middle;
    }
    return high;
}

// Light from below the feet belongs to another storey.
float lightOn(const rpc::Sphere& mover, const rpc::MoverLamps::Candidate& lamp) {
    if (lamp.position.y < mover.center.y - mover.radius) return 0;
    return lamp.power * share(lamp, Vector3DistanceSqr(mover.center, lamp.position));
}
} // namespace

namespace rpc {
void MoverLamps::enable(bool value) {
    if (on != value) places = {};
    on = value;
}

std::optional<int> MoverLamps::find(Vector3 lamp) const {
    const auto it = std::ranges::find_if(places, [&](const Place& p) { return p.taken && same(p.lamp, lamp); });
    if (it == places.end()) return std::nullopt;
    return int(it - places.begin());
}

void MoverLamps::choose(std::span<const Candidate> lamps, const Movers& movers, Vector3 viewer) {
    if (!on) return;
    struct Ranked {
        float light;
        const Candidate* lamp;
        int figures;
    };
    std::vector<Ranked> ranked;
    for (const auto& lamp : lamps) {
        float sum = 0;
        int lit = 0;
        for (const auto& mover : movers.whole) {
            const float light = lightOn(mover, lamp);
            sum += light / (1 + Vector3DistanceSqr(mover.center, viewer) / (attention * attention));
            lit += light > dim * lamp.power;
        }
        if (lit) ranked.push_back({find(lamp.position) ? sum * loyalty : sum, &lamp, lit});
    }
    std::ranges::sort(ranked, std::greater{}, &Ranked::light);
    size_t count = 0;
    for (int figures = 0; count < std::min<size_t>(ranked.size(), limit); ++count) {
        figures += ranked[count].figures;
        if (count && (figures > crowd || ranked[count].light < faintest * ranked[0].light)) break;
    }
    ranked.resize(count);

    for (auto& place : places) {
        if (!place.taken) continue;
        const bool wanted =
            std::ranges::any_of(ranked, [&](const auto& r) { return same(r.lamp->position, place.lamp); });
        place.strength = std::min(1.0f, place.strength + (wanted ? fade : -fade));
        if (place.strength <= 0) place = {};
    }
    for (const auto& [light, lamp, figures] : ranked) {
        if (find(lamp->position)) continue;
        const auto free = std::ranges::find(places, false, &Place::taken);
        if (free == places.end()) break;
        *free = {lamp->position, rangeOf(*lamp), fade, true};
    }
    marks = {};
    for (int i = 0; i < limit; ++i)
        if (places[i].taken)
            for (const auto& part : movers.parts)
                if (stage(i).touches(part)) mark(i, part);
}

// Mark every cell that a sphere can touch on each face, with the same axes as LampShadows::clip.
void MoverLamps::mark(int place, const Sphere& part) {
    const auto away = part.center - places[place].lamp;
    const float at[]{away.x, away.y, away.z}, radius = part.radius + blur;
    for (int face = 0; face < faces; ++face) {
        const int axis = face / 2;
        const float sign = face % 2 ? -1.0f : 1.0f, depth = sign * at[axis];
        if (depth + radius <= 0) continue;
        const float near = std::max(depth - radius, 0.05f), far = depth + radius;
        const auto range = [&](float middle) {
            const float low = middle - radius, high = middle + radius;
            const auto cell = [](float slope) {
                return std::clamp(int(std::floor((0.5f * slope + 0.5f) * across)), -1, across);
            };
            return std::pair{cell(low / (low < 0 ? near : far)), cell(high / (high > 0 ? near : far))};
        };
        const auto [left, right] = range(-sign * at[(axis + 1) % 3]);
        const auto [bottom, top] = range(at[(axis + 2) % 3]);
        for (int y = std::max(bottom, 0); y <= std::min(top, across - 1); ++y)
            for (int x = std::max(left, 0); x <= std::min(right, across - 1); ++x) {
                const int bit = (place * faces + face) * across * across + y * across + x;
                marks[bit / 32] |= 1u << (bit % 32);
            }
    }
}
} // namespace rpc
