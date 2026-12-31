#pragma once

#include <raylib.h>

#include <algorithm>
#include <array>
#include <cstddef>
#include <span>

namespace rpc {
// Something that a foot or a wheel leaves on the ground. Mirrors four vectors in shaders/tracks.vs. The numbers for
// shape and matter come from games/linden/scenery/marks/kinds.lua.
struct Mark {
    Vector3 position;
    float yaw;
    float length, width; // in metres, a negative width mirrors the shape for a left foot
    float shape, matter;
    float rise; // of the ground in the direction of the yaw
    float strength, life;
    float born;
    float above;    // height over the still water in front of a beach
    float exposure; // of that beach to the waves, zero elsewhere
    float open;     // one where rain can fall
    float falloff;  // exponential decay per metre along a tyre mark, zero for uniform marks
};
static_assert(sizeof(Mark) == 64);

// The most recent marks. A new one takes the place of the oldest.
class Marks {
  public:
    static constexpr std::size_t limit = 2048;

    void add(const Mark& mark) {
        entries[next] = mark;
        next = (next + 1) % limit;
        used = std::max(used, next == 0 ? limit : next);
    }
    std::span<const Mark> all() const { return std::span(entries).first(used); }

  private:
    std::array<Mark, limit> entries{};
    std::size_t next = 0, used = 0;
};
} // namespace rpc
