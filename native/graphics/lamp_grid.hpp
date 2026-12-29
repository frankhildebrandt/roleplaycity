#pragma once

#ifdef RPC_GPU
#include <raymath.h>
#include <span>
#else
#include "program.hpp"
#endif

#include "spots.hpp"

#include <array>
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

    // Place the fixed lamps. The moving ones have to follow anew.
    void rebuild(Vector3 viewer, std::vector<LampSphere> fixed);
    // Add the moving lamps behind the fixed ones and forget those of the last frame. Return whether a list changed.
    bool move(const std::vector<LampSphere>& moving);
    void publish() const;

    // Corner and cell size of both grids for the shader.
    const std::array<Vector4, 2>& corners() const { return places; }

  private:
    using List = std::array<uint8_t, listed>;
    static_assert(sizeof(List) == 16);

    template <class Visit> void insert(int level, uint8_t index, Visit visit);
    void put(List& list, uint8_t index, Vector3 center) const;

#ifndef RPC_GPU
    unsigned int texture = 0;
#endif
    std::array<Vector4, 2> places{};
    std::vector<List> cells;
    std::vector<LampSphere> lamps;
    size_t fixedCount = 0;
    std::vector<std::pair<size_t, List>> touched; // lists of the fixed lamps below the moving ones
};
} // namespace rpc
