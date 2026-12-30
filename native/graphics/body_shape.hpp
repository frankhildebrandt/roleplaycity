#pragma once

#include <vector>

namespace rpc {
// The fitted triangles of one part in the bind pose. Hair needs the roots on the skin and the cloth above them.
// The search for clipping compares the same layers.
struct BodyShape {
    std::vector<float> rest;      // before the figure was shaped, so that a pattern keeps its place on every body
    std::vector<float> positions; // after all fitting
    std::vector<float> normals, joints, weights;
    std::vector<unsigned short> indices;
    std::vector<unsigned char> loose; // set for every point that the vertex shader lets hang
};
} // namespace rpc
