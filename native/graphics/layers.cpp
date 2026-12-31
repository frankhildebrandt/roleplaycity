#include "layers.hpp"
#include "geometry.hpp"

#include <algorithm>
#include <numeric>
#include <utility>

namespace rpc {
namespace {
using gpu::Layer;

// Leaves and pictures of distant trees only occur in meshes that sway. The vertex shader still halves the tags of
// furnished windows. Keep the tags in step with shaders/programs.glsl.
Layer layerOf(uint8_t tag, bool leaf, bool swaying) {
    switch (tag) {
    case 0x08: return Layer::sky;
    case 0x03: case 0x06: case 0x07: return Layer::water;
    case 0x09: case 0x0a: case 0x0b: case 0x0c: case 0x0d: case 0x15: case 0x16:
    case 0x19: case 0x1a: case 0x1b: case 0x1c: return Layer::windows;
    case 0x10: case 0x11: case 0x14: case 0x17: case 0x1e: case 0x1f: return Layer::ground;
    case 0x3d: return Layer::lacquer;
    case 0x3e: return Layer::panes;
    case 0x2c: case 0x2d: return swaying && leaf ? Layer::foliage : Layer::solid;
    case 0x2f: return swaying ? Layer::cards : Layer::solid;
    default: return Layer::solid;
    }
}
} // namespace

gpu::LayerSizes arrange(std::vector<uint32_t>& order, const std::vector<Color>& colors,
                        const std::vector<Vector2>& secondary, bool swaying) {
    const auto vertices = order.empty() ? colors.size() : order.size();
    std::vector<uint8_t> layers(vertices / 3);
    gpu::LayerSizes sizes{};
    for (std::size_t i = 0; i < layers.size(); ++i) {
        const auto first = order.empty() ? 3 * i : order[3 * i];
        const bool leaf = !secondary.empty() && isFoliage(secondary[first]);
        layers[i] = static_cast<uint8_t>(layerOf(colors[first].a, leaf, swaying));
        sizes[layers[i]] += 3;
    }
    if (std::ranges::is_sorted(layers)) return sizes;

    gpu::LayerSizes next{};
    std::exclusive_scan(sizes.begin(), sizes.end(), next.begin(), 0u);
    std::vector<uint32_t> sorted(vertices);
    for (std::size_t i = 0; i < vertices; ++i)
        sorted[next[layers[i / 3]]++] = order.empty() ? static_cast<uint32_t>(i) : order[i];
    order = std::move(sorted);
    return sizes;
}
} // namespace rpc
