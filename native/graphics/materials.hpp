#pragma once

#include "program.hpp"

#include <array>
#include <string>

namespace rpc {
// Bakes the procedural materials into two texture arrays with mipmaps, one layer for each recipe.
// The recipes live in shaders/recipes_*.glsl, their order in shaders/material_list.glsl.
class Materials {
  public:
    Materials(const std::string& vertex, const std::string& fragment);
    Materials(const Materials&) = delete;
    Materials& operator=(const Materials&) = delete;
    ~Materials();

    // Draw all layers again with this many texels per side.
    void bake(int side);

  private:
    enum Map { color, relief };

    void allocate(Map map) const;

    Program program;
    int layer, width;
    int size = 0;
    std::array<unsigned int, 2> maps{};
    unsigned int framebuffer = 0, triangle = 0;
};
} // namespace rpc
