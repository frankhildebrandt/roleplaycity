#pragma once

#include <raylib.h>

#include <array>
#include <cstdint>
#include <vector>

namespace rpc {
// One raised piece of cloth between two edges with the same number of points, in metres around the place.
struct AppliquePatch {
    int role;
    float lift;
    std::vector<Vector2> left, right;
};

// A fixed place on the bind pose. It can take the ornament of the cut away and carry patches of its own.
struct AppliquePlace {
    bool back, edge;
    Vector2 origin;
    Rectangle cleared;
    std::vector<AppliquePatch> patches;
};
using Appliques = std::vector<AppliquePlace>;

// Every vertex stream of one garment while it is being fitted. Streams a garment does not use stay empty.
struct ClothStreams {
    static constexpr std::size_t morphs = 8;
    std::vector<float>&positions, &normals, &uv, &secondary, &mask, &light, &joints, &weights;
    std::array<std::vector<float>, morphs>& deltas;
    std::vector<std::uint16_t>& indices;
};

// Drop the separate ornaments of the cut inside each cleared area. Zips, seams and the cloth itself stay.
void clearAppliques(const std::vector<float>& positions, std::vector<std::uint16_t>& indices, const Appliques& places);

// Lay the patches on the fitted cloth. Every new vertex takes over the weights, folds and morphs below it.
// A place is found on the garment as it was sewn, so it stays on the same cloth for every figure.
void layAppliques(ClothStreams cloth, const std::vector<float>& sewn, const Appliques& places);
} // namespace rpc
