#pragma once

#include "frame.hpp"
#include "lawn.hpp"

#include <span>
#include <vector>

namespace rpc {
// Squares of ground that show grass, grouped by how many blades each of them may need. The blades of a square have a
// fixed order, and the later ones only stand close to the eye. See shaders/grass.vs.
class LawnPatches {
  public:
    static constexpr float size = 4; // metres along a patch

    // Blades per square metre at most, metres to the last one, then how fast they thin out in between.
    static constexpr Vector4 spread{240, 95, 6, 1.5f};

    struct Batch {
        int blades = 0;                // for each patch
        std::vector<Vector4> patches; // column and row
    };

    // Collect what the camera sees, the closest patches first. Bare ground has none.
    std::span<const Batch> gather(const LawnTiles& ground, const Frame& frame);

  private:
    std::vector<Batch> batches;
};
} // namespace rpc
