#pragma once

#include "beams.hpp"
#include "color.hpp"
#include "lamp_grid.hpp"
#include "lamp_shadows.hpp"
#include "mover_lamps.hpp"
#include "spots.hpp"

#ifdef RPC_GPU
#include <SDL3/SDL_timer.h>
#endif

#include <array>
#include <cstddef>
#include <optional>
#include <utility>
#include <vector>

namespace rpc {
// Lamps in the open carry farther and show a halo. Lamps on the move, like those of cars, cast no shadow.
enum class Mount { room, open, moving };

// A lamp in linear colour. Without a cone it shines in all directions.
struct Lamp {
    Vector3 position;
    float radius;
    Vector3 light;
    Mount mount;
    std::optional<Cone> cone{};
};

// Collects the lamps of a frame and hands the nearest ones to every program.
class Lamps {
  public:
    // The moving lamps have places of their own, so a passing car leaves the lists of all others alone.
    static constexpr int limit = 255, mobile = 32;
    // Bytes before the first lamp in shaders/lamp_block.glsl.
    static constexpr size_t head = 2 * sizeof(Vector4) + Spots::limit * sizeof(Spots::Entry) +
                                   sizeof(MoverLamps::Cells);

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
    // The light of a lamp as the eye sees it.
    static Vector3 color(uint32_t rgb, const std::optional<Cone>& cone);

    // Closed floors belong to the fixed lamps of their building and are submitted together with them.
    void add(Slab slab) { slabs.push_back(std::move(slab)); }

    // The scene submits fixed fixtures first. Moving lights are appended independently on each frame.
    void saveFixtures() { fixtures = submitted, fixedSlabs = slabs; }
    void useFixtures() { submitted = fixtures, slabs = fixedSlabs; }

    // Take over all lamps since the last call, as seen by a player at this point. The movers are the people and
    // vehicles around.
    void publish(Vector3 viewer, const Movers& movers = {});
    // Street lamps shine down through moist air.
    void castBeams(Beams& beams) const;
    int count() const { return static_cast<int>(order.size()); }
    // How far a lamp of this colour already stands for something that glows at this place, from zero to one.
    float stands(Vector3 place, Vector3 light) const;

    // The next lamp whose surroundings have to be drawn.
#ifdef RPC_GPU
    std::optional<int> stale() const { return cubes.stale(SDL_GetTicksNS() * 1e-9); }
#else
    std::optional<int> stale() const { return cubes.stale(GetTime()); }
#endif
    float reach(int place) const;
    LampShadows& shadows() { return cubes; }
    Spots& spots() { return cones; }
    MoverLamps& movers() { return stage; }

  private:
    // Mirrors the structure in shaders/lamp_block.glsl.
    struct Entry {
        Vector3 position;
        float core;
        Vector3 light;
        float edge;
        float place, shade, halo, mover;
    };
    struct Block {
        std::array<Vector4, 2> grid;
        std::array<Spots::Entry, Spots::limit> spots;
        MoverLamps::Cells movers;
        std::array<Entry, limit> lamps;
    };
    static_assert(sizeof(Entry) == 48 && offsetof(Block, lamps) == head);
    static_assert(offsetof(Entry, light) == 16 && offsetof(Entry, place) == 32);

    bool rearranged(Vector3 viewer) const;
    void arrange(Vector3 viewer);
    std::vector<LampSphere> choose(size_t from, size_t to, size_t count, Vector3 viewer);
    void aim(Vector3 viewer);
    void cast(const Movers& movers, Vector3 viewer);
    Entry entry(const Lamp& lamp, int place, Vector3 viewer) const;

    LampGrid grid;
    LampShadows cubes;
    Spots cones;
    MoverLamps stage;
    Block block{};
    std::vector<Lamp> submitted, known, fixtures;
    std::vector<Slab> slabs, fixedSlabs;
    size_t still = 0, knownStill = 0; // lamps before the first moving one
    std::vector<size_t> order;
    std::vector<int> assigned;
    Vector3 anchor{};
    int switches = 0; // of the shadows, at the last arrangement
#ifdef RPC_GPU
    auto blockBytes() const { return std::as_bytes(std::span(&block, 1)); }
    gpu::LampBuffers buffers;
#else
    unsigned int buffer = 0;
#endif
};
} // namespace rpc
