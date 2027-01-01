#pragma once

#ifdef RPC_GPU
#include "gpu/lamp.hpp"
#include <raymath.h>
#else
#include "program.hpp"
#endif

#include "spots.hpp"

#include <array>
#include <optional>
#include <vector>

namespace rpc {
// Keeps a small depth cube of the scenery around each of the nearest lamps, so their light stays in its room.
// Lamps and walls stand still: a cube is drawn once and only looked at again after some seconds, for doors.
class LampShadows {
  public:
    static constexpr int faces = 6;
    static_assert(faces == Spots::layer);
    // Scenery closer to the lamp casts no shadow.
    static constexpr float nearClip = 0.5f;

    // A place in the atlas. The shadow and the wider reach of the light fade in once it has been drawn.
    struct Place {
        Vector3 lamp{};
        float strength = 0;
        double drawn = -1;
        bool taken = false;
    };

    LampShadows();
    LampShadows(const LampShadows&) = delete;
    LampShadows& operator=(const LampShadows&) = delete;
    ~LampShadows();

    // The texels along one face of a cube. A new size empties the atlas like a switch does.
    static constexpr int coarse = 128;
    void enable(bool value, int texels = coarse);
    // Counts the switches that emptied the atlas. All lamps need new places after each of them.
    int switches() const { return switched; }

    // Lamps keep their place while they stay among the nearest. The rest go to new ones.
    void assign(const std::vector<Vector3>& nearest);
    std::optional<int> find(Vector3 lamp) const;
    const Place& place(int index) const { return places[index]; }
    void advance();
    // Lamps whose cube has not been drawn yet.
    int waiting() const;

    // The first place without a cube, otherwise the oldest one.
    std::optional<int> stale(double now) const;
#ifdef RPC_GPU
    // The caller ends each face's pass before starting the next one.
    SDL_GPURenderPass* begin(int place, int face) const;
    // Cones share one more layer behind the faces of the cubes.
    SDL_GPURenderPass* beginSpot(int place) const;
    // One pass for the cubes of everything that moves, a row per lamp and a column per face of its cube.
    SDL_GPURenderPass* beginMovers() const { return atlas.clear(Spots::layer + 1); }
    void aimMover(SDL_GPURenderPass* pass, int row, int face) const;
    SDL_GPUTexture* texture() const { return atlas.texture(); }
    static constexpr SDL_GPUTextureFormat format() { return gpu::LampAtlas::format; }
#else
    void begin(int place, int face) const;
#endif
    void finish(int place, double now);
    static Matrix clip(int face);

  private:
#ifdef RPC_GPU
    gpu::LampAtlas atlas;
#else
    unsigned int texture = 0;
    std::array<unsigned int, faces> targets{};
#endif
    std::vector<Place> places;
    bool enabled = true;
    int switched = 0, size = coarse;
};
} // namespace rpc
