#pragma once

#include "frustum.hpp"

#include <array>
#include <cstdint>
#include <optional>
#include <span>
#include <vector>

namespace rpc {
// What moves, as one sphere for the whole and smaller ones that follow its shape.
struct Movers {
    std::vector<Sphere> whole, parts;
};

// Chooses the few lamps whose light throws the shadows of people and vehicles. Each keeps its place in the atlas while
// its shadow fades in and out, so nobody sees the choice change.
class MoverLamps {
  public:
    static constexpr int limit = 4, faces = 6, across = 16;
    // One bit per cell of a cube face, set where something may stand. See shaders/mover_shadow.glsl.
    using Cells = std::array<std::uint32_t, limit * faces * across * across / 32>;

    // A lamp with the brightness at its centre. The core is one over the squared distance at which that has halved.
    struct Candidate {
        Vector3 position;
        float reach, power, core;
    };
    struct Place {
        Vector3 lamp{};
        float range = 0;    // beyond it the light is too weak for a shadow
        float strength = 0;
        bool taken = false;
    };

    void enable(bool value);
    bool enabled() const { return on; }

    // Call once per frame with everything that moves near the viewer.
    void choose(std::span<const Candidate> lamps, const Movers& movers, Vector3 viewer);
    std::optional<int> find(Vector3 lamp) const;
    const std::array<Place, limit>& all() const { return places; }
    // The part of the world in which something can throw a shadow in the light of this place.
    Sphere stage(int place) const { return {places[place].lamp, places[place].range}; }
    const Cells& cells() const { return marks; }

  private:
    void mark(int place, const Sphere& part);

    std::array<Place, limit> places{};
    Cells marks{};
    bool on = false;
};
} // namespace rpc
