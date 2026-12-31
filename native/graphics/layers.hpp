#pragma once

#include "gpu/layers.hpp"

#include <raylib.h>
#include <vector>

namespace rpc {
// Sort the triangles of painted geometry by the program that draws them and return the size of every layer. Without an
// order the vertices themselves form the triangles, and none is made if all of them share a layer.
gpu::LayerSizes arrange(std::vector<uint32_t>& order, const std::vector<Color>& colors,
                        const std::vector<Vector2>& secondary, bool swaying);
} // namespace rpc
