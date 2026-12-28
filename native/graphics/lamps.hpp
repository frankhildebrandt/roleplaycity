#pragma once

#include "beams.hpp"
#include "lamp_grid.hpp"
#include "lamp_shadows.hpp"

#ifdef RPC_GPU
#include <SDL3/SDL_timer.h>
#endif

#include <array>
#include <cstddef>
#include <optional>
#include <vector>

namespace rpc {
// Lamps in the open carry farther and show a halo. Lamps on the move, like those of cars, cast no shadow.
enum class Mount { room, open, moving };

// A point light in linear colour.
struct Lamp {
    Vector3 position;
    float radius;
    Vector3 light;
    Mount mount;
};

// Collects the lamps of a frame and hands the nearest ones to every program.
class Lamps {
  public:
    static constexpr int limit = 255;

    Lamps();
    Lamps(const Lamps&) = delete;
    Lamps& operator=(const Lamps&) = delete;
#ifdef RPC_GPU
    SDL_GPUBuffer* entries() const { return buffers.entries(); }
    SDL_GPUBuffer* cells() const { return buffers.cells(); }
#else
    ~Lamps() { glDeleteBuffers(1, &buffer); }
#endif

    void add(const Lamp& lamp) { submitted.push_back(lamp); }

    // The scene submits fixed fixtures first. Moving lights are appended independently on each frame.
    void saveFixtures() { fixtures = submitted; }
    void useFixtures() { submitted = fixtures; }

    // Take over all lamps since the last call, as seen by a player at this point.
    void publish(Vector3 viewer);
    // Street lamps shine down through moist air.
    void castBeams(Beams& beams) const;
    int count() const { return static_cast<int>(order.size()); }

    // The next lamp whose surroundings have to be drawn.
#ifdef RPC_GPU
    std::optional<int> stale() const { return cubes.stale(SDL_GetTicksNS() * 1e-9); }
#else
    std::optional<int> stale() const { return cubes.stale(GetTime()); }
#endif
    float reach(int place) const;
    LampShadows& shadows() { return cubes; }

  private:
    // Mirrors the structure in shaders/lamp_block.glsl.
    struct Entry {
        Vector3 position;
        float core;
        Vector3 light;
        float edge;
        float place, shade, halo, spare;
    };
    struct Block {
        std::array<Vector4, 2> grid;
        std::array<Entry, limit> lamps;
    };
    static_assert(sizeof(Block) == 32 + limit * 48);
    static_assert(offsetof(Entry, light) == 16 && offsetof(Entry, place) == 32);

    bool rearranged(Vector3 viewer) const;
    void arrange(Vector3 viewer);
    Entry entry(const Lamp& lamp, int place, Vector3 viewer) const;

    LampGrid grid;
    LampShadows cubes;
    Block block{};
    std::vector<Lamp> submitted, known, fixtures;
    std::vector<size_t> order;
    std::vector<int> assigned;
    Vector3 anchor{};
#ifdef RPC_GPU
    auto blockBytes() const { return std::as_bytes(std::span(&block, 1)); }
    gpu::LampBuffers buffers;
#else
    unsigned int buffer = 0;
#endif
};
} // namespace rpc
