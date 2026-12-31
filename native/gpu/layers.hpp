#pragma once

#include <array>
#include <cstddef>
#include <cstdint>

namespace rpc::gpu {
// The parts of painted geometry in the order in which a scene draws them. On the graphics card each has a program of its
// own, see shaders/programs.glsl. The triangles of a mesh stand in the same order, only the weather has meshes for itself.
enum class Layer { solid, lacquer, ground, foliage, cards, windows, water, sky, panes, weather };

// How many vertices of a mesh belong to every layer.
using LayerSizes = std::array<uint32_t, static_cast<std::size_t>(Layer::weather)>;
} // namespace rpc::gpu
