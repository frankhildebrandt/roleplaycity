#pragma once

#include <raylib.h>
#include <raymath.h>

#include <algorithm>
#include <cstddef>
#include <iterator>
#include <span>
#include <vector>

namespace rpc {
// A foot, a body or a wheel that presses plants down on its way between two places. Mirrors two vectors in
// shaders/trodden.vs.
struct Tread {
    Vector2 from, to; // x and z
    float radius;
    float press; // one lays blades flat, less only pushes them aside
    float life;  // seconds until the plants stand again, zero while somebody is there
    float born;

    Vector2 middle() const { return Vector2Scale(Vector2Add(from, to), 0.5f); }
    float reach() const { return 0.5f * Vector2Distance(from, to) + radius; }
};
static_assert(sizeof(Tread) == 32);

// A ring that opens on the water, with the foam in its middle. Mirrors two vectors in shaders/ripples.vs.
struct Ripple {
    static constexpr float speed = 0.7f; // metres per second

    Vector2 place;      // x and z
    float radius;       // at the start
    float slope;
    float length;       // of the wave
    float foam;
    float life;
    float born;

    Vector2 middle() const { return place; }
    float reach() const { return radius + speed * life + 1.6f * length; }
};
static_assert(sizeof(Ripple) == 32);

// What a map around the camera shows. Stamps with a life stay until it is over, and the oldest make room when there are
// too many. The others last for a single frame.
template <class Stamp> class Stamps {
  public:
    static constexpr std::size_t limit = 8192;

    void add(const Stamp& stamp) {
        if (stamp.life <= 0) {
            passing.push_back(stamp);
            return;
        }
        if (lasting.size() < limit) lasting.push_back(stamp);
        else lasting[next] = stamp;
        next = (next + 1) % limit;
    }

    // Everything within this distance along each axis, at most as many as the limit.
    std::span<const Stamp> gather(Vector3 eye, float distance, float time) {
        const auto near = [&](const Stamp& stamp) {
            const auto away = Vector2Subtract(stamp.middle(), {eye.x, eye.z});
            return std::max(std::abs(away.x), std::abs(away.y)) < distance + stamp.reach();
        };
        drawn.clear();
        std::ranges::copy_if(passing, std::back_inserter(drawn), near);
        std::ranges::copy_if(lasting, std::back_inserter(drawn), [&](const Stamp& stamp) {
            return time >= stamp.born && time < stamp.born + stamp.life && near(stamp);
        });
        passing.clear();
        return std::span(drawn).first(std::min(drawn.size(), limit));
    }

  private:
    std::vector<Stamp> lasting, passing, drawn;
    std::size_t next = 0;
};
} // namespace rpc
