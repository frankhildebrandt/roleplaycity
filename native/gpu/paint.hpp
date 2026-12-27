#pragma once

#include "canvas.hpp"

#include <optional>
#include <vector>

namespace rpc::gpu {
// One Lua overlay owns its transform stack and world drawing state.
class Painter {
  public:
    void push(float x, float y, float scale);
    void pop();
    void depth(bool enabled) { testDepth = enabled; }
    void beginSigns(float x, float y, float z) { signEye = Vector3{x, y, z}; }
    void endSigns() { signEye.reset(); }
    void line3d(float x, float y, float z, float bx, float by, float bz, uint32_t rgb) const;

    void rect(float x, float y, float w, float h, float radius, uint32_t rgb);
    void circle(float x, float y, float radius, uint32_t rgb);
    void glow(float x, float y, float rx, float ry, uint32_t rgb);
    void line(float x, float y, float bx, float by, float width, uint32_t rgb);
    void triangle(float x, float y, float bx, float by, float cx, float cy, uint32_t rgb);
    void arc(float x, float y, float radius, float width, float from, float to, uint32_t rgb);

    void screen(std::span<Ink> vertices, Atlas atlas = 0) const;
    void sign(std::span<Ink> vertices, Atlas atlas, Vector3 center, float scale, float yaw) const;

  private:
    struct Transform {
        float x = 0, y = 0, scale = 1;
    };
    std::vector<Transform> stack{{}};
    std::optional<Vector3> signEye;
    bool testDepth = true;
    std::vector<Ink> shape;

    void quad(Vector2 a, Vector2 b, Vector2 c, Vector2 d, Color tint);
    void sector(Vector2 center, Vector2 radii, float from, float to, int segments, Color inner, Color outer);
};
} // namespace rpc::gpu
