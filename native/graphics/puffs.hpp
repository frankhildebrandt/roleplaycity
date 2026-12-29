#pragma once

#include <raylib.h>
#include <raymath.h>

#include <algorithm>
#include <cstddef>
#include <span>
#include <vector>

namespace rpc {
// A short-lived cloud that stays behind where it arose: spray, dust or exhaust. Mirrors five vectors in
// shaders/puffs.vs. The kinds come from games/linden/scenery/wake/kinds.lua.
struct Puff {
    Vector3 position;
    float born;
    Vector3 velocity;
    float life;
    Vector3 color;
    float cover; // one hides what is behind it
    Vector3 glow; // light from a lamp at its place of birth, thins out as the puff grows
    float grit;
    float size, growth; // radius at birth and what it gains until the end, in metres
    float rise;
    float puddle; // how much of it depends on standing water
};
static_assert(sizeof(Puff) == 80);

// The puffs in the air. When there are too many, the oldest go first.
class Puffs {
  public:
    static constexpr std::size_t limit = 1024;

    void add(const Puff& puff) {
        if (entries.size() == limit) entries.erase(entries.begin());
        entries.push_back(puff);
    }

    // Everything that still lives, from far to near.
    std::span<const Puff> visible(Vector3 eye, float time) {
        std::erase_if(entries, [&](const Puff& puff) { return time >= puff.born + puff.life || time < puff.born - 1; });
        sorted = entries;
        std::ranges::sort(sorted, std::greater{}, [&](const Puff& puff) {
            return Vector3DistanceSqr(puff.position, eye);
        });
        return sorted;
    }

  private:
    std::vector<Puff> entries, sorted;
};
} // namespace rpc
