#pragma once
#include <span>
#include <vector>

namespace rpc {
// Return an alternate index stream into the original skinned vertex and morph buffers.
std::vector<unsigned short> bodyLod(std::span<const float> positions, std::span<const float> normals,
                                    std::span<const unsigned short> indices,
                                    std::span<const unsigned> groups = {});
} // namespace rpc
