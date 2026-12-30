#pragma once

#include <raylib.h>

#include <vector>

namespace rpc {
// Bind-pose triangles of one layer below a thin garment. A raised trim marks elastic and seams.
struct Silhouette {
    // The share of the arm joints in every vertex sets sleeves apart from the trunk.
    std::vector<float> positions, relief, arm;
    std::vector<unsigned short> indices;
};

// Projects the layers below a garment onto a front and a back view of the bind pose.
class SheerMap {
  public:
    static constexpr int side = 256;
    SheerMap();
    // A layer that only covers the front leaves the back view as it is.
    void add(const Silhouette& layer, unsigned int color, bool cloth, bool front = false);
    // Coverage, relief, depth and presence on top, the colour of the outermost layer below.
    Image image();

  private:
    struct Texel {
        float depth = -1, coverage = 0, relief = 0;
        Vector3 color{};
        float rank = -1;
    };
    void draw(const Vector3 (&corners)[3], const float (&relief)[3], Vector3 color, bool cloth, int view);
    void spread(int view);
    void soften(int view);
    std::vector<Texel> views[2];
};
} // namespace rpc
