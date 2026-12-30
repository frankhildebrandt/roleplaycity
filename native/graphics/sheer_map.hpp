#pragma once

#include <raylib.h>

#include <vector>

namespace rpc {
// Bind-pose triangles of one layer below a thin garment. A raised trim marks elastic and seams.
struct Silhouette {
    std::vector<float> positions, relief;
    std::vector<unsigned short> indices;
};

// Projects the layers below a garment onto a front and a back view of the bind pose.
class SheerMap {
  public:
    static constexpr int side = 512;
    explicit SheerMap(float strength);
    void add(const Silhouette& layer, unsigned int color, bool cloth);
    // Coverage, relief, depth and presence on top, the colour of the outermost layer below.
    Image image();

  private:
    struct Texel {
        float depth = -1, coverage = 0, relief = 0;
        Vector3 color{};
    };
    void draw(const Vector3 (&corners)[3], const float (&relief)[3], Vector3 color, bool cloth, int view);
    void spread(int view);
    void soften(int view);
    float strength;
    std::vector<Texel> views[2];
};
} // namespace rpc
