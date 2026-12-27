#pragma once

#ifdef RPC_GPU
#include <raymath.h>
#include <span>
#else
#include "program.hpp"
#endif

#include <array>
#include <cstdint>
#include <vector>

namespace rpc {
// The reach of one lamp, with its brightness at the centre to rank the lamps of a crowded cell.
struct LampSphere {
    Vector3 center;
    float reach, power;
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

    void rebuild(Vector3 viewer, const std::vector<LampSphere>& lamps);

    // Corner and cell size of both grids for the shader.
    const std::array<Vector4, 2>& corners() const { return places; }

  private:
    using List = std::array<uint8_t, listed>;
    static_assert(sizeof(List) == 16);

    void insert(int level, uint8_t index, const std::vector<LampSphere>& lamps);
    static void put(List& list, uint8_t index, Vector3 center, const std::vector<LampSphere>& lamps);

#ifndef RPC_GPU
    unsigned int texture = 0;
#endif
    std::array<Vector4, 2> places{};
    std::vector<List> cells;
};
} // namespace rpc
