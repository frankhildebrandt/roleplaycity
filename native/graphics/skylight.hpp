#pragma once

#include "frame.hpp"
#ifndef RPC_GPU
#include "program.hpp"
#endif

#include <algorithm>
#include <array>
#include <cmath>
#include <string>

namespace rpc {
// Keep in step with shaders/skylight_grid.glsl. Axes are X, Z, Y.
class SkylightGrid {
  public:
    static constexpr int side = 96, height = 36, texels = 576, slicesPerFrame = 4;
    static_assert(height % slicesPerFrame == 0);

    // Look straight down. Move in whole layers so unchanged places keep exactly the same values.
    Matrix locate(Vector3 focus) {
        constexpr float voxel = 1.5f, span = side * voxel, stride = 12;
        const auto snap = [](float value) { return std::floor(value / stride + 0.5f) * stride; };
        pending = {snap(focus.x) - span / 2, std::floor(focus.y / 6) * 6 - 6, snap(focus.z) - span / 2};
        Matrix clip{};
        clip.m0 = 2 / span;
        clip.m9 = -2 / span;
        clip.m6 = -2 / 600.0f;
        clip.m12 = -1;
        clip.m13 = 1;
        clip.m14 = 0.5f;
        clip.m15 = 1;
        return clip;
    }

    Vector3 origin() const { return pending; }
    void restart() { next = 0; }
    bool baking() const { return next < height; }
    int remaining() const { return height - next; }
    int current() const { return active; }
    void publish(Frame& frame) const { frame.skylight = corner; }

    // Keep sampling the previous volume and its corner until every replacement slice is complete.
    template <class Draw> void advance(Draw draw) {
        if (!baking()) return;
        const int target = 1 - active;
        draw(target, next);
        next += slicesPerFrame;
        if (baking()) return;
        active = target;
        corner = {pending.x, pending.y, pending.z, 1};
    }

  private:
    int next = height, active = 0;
    Vector3 pending{};
    Vector4 corner{};
};

#ifndef RPC_GPU
// Estimates how much sky each point in a block of air around the player can see. A height map from above
// feeds the estimate, which is spread over several frames and then replaces the previous block.
class Skylight {
  public:
    Skylight(const std::string& vertex, const std::string& fragment);
    Skylight(const Skylight&) = delete;
    Skylight& operator=(const Skylight&) = delete;
    ~Skylight();

    // Open the height map. The returned matrix maps positions relative to origin().
    Matrix begin(Vector3 focus);
    void finish();
    Vector3 origin() const { return grid.origin(); }
    int remaining() const { return grid.remaining(); }

    void advance();
    void publish(Frame& frame) const;

  private:
    RenderTexture cover{};
    std::array<unsigned int, 2> volumes{};
    unsigned int framebuffer = 0, triangle = 0;
    Program program;
    int slice;
    SkylightGrid grid;
};
#endif
} // namespace rpc
