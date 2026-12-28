#pragma once

#include "geometry.hpp"

#include <sol/sol.hpp>

#include <algorithm>
#include <cmath>
#include <cstddef>
#include <stdexcept>
#include <utility>
#include <vector>

namespace rpc {
// The published terrain is immutable until the next complete footprint replaces it.
// Retain each Lua mesh as long as the native list uses its address.
class TerrainBatch {
    struct Patch {
        sol::object owner;
        const Geometry* mesh;
        double x, z, size;
        bool near, doors = false;
    };

  public:
    void add(sol::object mesh, double x, double z, double size, bool near) {
        const auto* geometry = mesh.as<sol::optional<Geometry*>>().value_or(nullptr);
        if (!geometry) throw std::invalid_argument("Missing terrain mesh");
        patches.push_back({std::move(mesh), geometry, x + size / 2, z + size / 2, size, near});
    }

    // Broad phase only. The draw list still tests the 3D bounds against the actual frustum.
    template <class Renderer>
    void draw(Renderer& renderer, double x, double z, double dx, double dz, double shadow,
              bool close, bool overview) const {
        for (const auto& patch : patches) {
            if (close && !patch.near) continue;
            const auto u = patch.x - x, v = patch.z - z;
            if (shadow > 0) {
                if (std::max(std::abs(u), std::abs(v)) >= shadow + patch.size / 2) continue;
            } else if (!overview && u * dx + v * dz <= -patch.size * 0.71 - 16) {
                continue;
            }
            renderer.draw(*patch.mesh, 0, 0, 0, 0, 0, 0);
        }
    }

    void tile(sol::object mesh, double x, double z, bool near, bool doors) {
        add(std::move(mesh), x, z, 0, near);
        patches.back().doors = doors;
    }

    // Street tiles use local vertices. Stop only where Lua must insert a live door in draw order.
    template <class Renderer>
    std::size_t drawTiles(Renderer& renderer, std::size_t index, double x, double z, double dx, double dz,
                          double shadow, bool reflection) const {
        while (index < patches.size()) {
            const auto& tile = patches[index++];
            const double u = tile.x - x, v = tile.z - z;
            if (shadow >= 0) {
                if (std::max(std::abs(u), std::abs(v)) >= shadow + 34) continue;
            } else if ((reflection && !tile.near) || u * dx - v * dz <= -55) {
                continue;
            }
            renderer.draw(*tile.mesh, static_cast<float>(tile.x), 0, static_cast<float>(tile.z), 0, 0, 0);
            if (tile.doors) return index;
        }
        return 0;
    }

  private:
    std::vector<Patch> patches;
};
} // namespace rpc
