#pragma once

#ifdef RPC_GPU
#include <raymath.h>
#include <span>
#else
#include "program.hpp"
#endif

#include "spots.hpp"

#include <array>
#include <cmath>
#include <cstdint>
#include <optional>
#include <utility>
#include <vector>

namespace rpc {
// The reach of one lamp, with its brightness at the centre to rank the lamps of a crowded cell.
struct LampSphere {
    Vector3 center;
    float reach, power;

    // A cone leaves most of its sphere dark.
    struct Beam {
        Vector3 apex;
        Cone cone;
        bool lights(Vector3 center, float size) const;
    };
    std::optional<Beam> beam{};

    // Distance from which scenery stops the light. Without a shadow it passes through everything.
    float shadowFrom = INFINITY;
};

// The closed floor between two storeys, in one piece except for its stairs and ramps.
struct Slab {
    struct Area { float left, back, right, front; };
    float bottom, top;
    Area area;
    std::vector<Area> openings;

    // Whether it lies within reach of a lamp and far enough away to stop its light.
    bool meets(const LampSphere& lamp) const;
    // Whether it keeps the light away from every corner of a cell.
    bool hides(const LampSphere& lamp, Vector3 center, float size) const;
};

// Lists the lamps that reach each cell of a fine grid around the player and a coarse one beyond it.
// The cells keep their place in the world, so turning or moving the camera never changes a list.
class LampGrid {
  public:
    static constexpr int side = 64, layers = 16, listed = 16;

    LampGrid();
    LampGrid(const LampGrid&) = delete;
    LampGrid& operator=(const LampGrid&) = delete;
#ifdef RPC_GPU
    // Each group of sixteen indices is one uvec4, ordered by x, z, y and grid level.
    auto lists() const { return std::as_bytes(std::span(cells)); }
#else
    ~LampGrid() { glDeleteTextures(1, &texture); }
#endif

    // Place the fixed lamps. Those behind a slab only take what the others leave. The moving ones have to follow anew.
    void rebuild(Vector3 viewer, std::vector<LampSphere> fixed, const std::vector<Slab>& slabs = {});
    // Add the moving lamps behind the fixed ones and forget those of the last frame. Return whether a list changed.
    bool move(const std::vector<LampSphere>& moving);
    void publish() const;

    // Corner and cell size of both grids for the shader.
    const std::array<Vector4, 2>& corners() const { return places; }

  private:
    using List = std::array<uint8_t, listed>;
    static_assert(sizeof(List) == 16);
    using Strengths = std::array<float, listed>;
    // What a moving lamp found in its place.
    struct Replaced {
        size_t cell;
        uint8_t place, index;
        float strength;
    };

    template <class Visit> void insert(int level, uint8_t index, Visit visit);
    void put(size_t cell, uint8_t index, float strength);

#ifndef RPC_GPU
    unsigned int texture = 0;
#endif
    std::array<Vector4, 2> places{};
    std::vector<List> cells;
    std::vector<Strengths> strengths; // light that each listed lamp adds, only valid in taken places
    std::vector<LampSphere> lamps;
    size_t fixedCount = 0;
    std::vector<Replaced> replaced; // in the order in which the moving lamps came
};
} // namespace rpc
