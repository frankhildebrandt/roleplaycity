#pragma once

#include <raylib.h>

#include <vector>

namespace rpc {
// The skin or one garment of a posed figure. A higher rank belongs further outside.
// Loose points hang freely in the vertex shader, so their place here is unknown.
struct WornLayer {
    int rank;
    std::vector<Vector3> points;
    std::vector<int> bones;
    std::vector<unsigned char> loose;
    std::vector<unsigned short> indices;
};

// A spot where an inner layer shows in front of the one that should cover it. Area in cm², gap in mm.
struct Crossing {
    int inner, outer;
    float area, gap;
    Vector3 place;
};

// Look at the figure along one direction and collect every spot wide enough to notice.
// Parents name the bone above each bone. Layers on distant bones may touch, like a hand on a thigh.
std::vector<Crossing> findCrossings(const std::vector<WornLayer>& layers, const std::vector<int>& parents,
                                    Vector3 view);
} // namespace rpc
