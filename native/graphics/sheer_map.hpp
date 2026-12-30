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
    static constexpr int side = 256;
    SheerMap();
    // Allow open cloth holes below the waist to cut through to real 3D legs and the background.
    void allowCutout() { mode = 1; }
    // Clip a bare-torso studio cover strictly to the chosen cover shape.
    void allowCover() { mode = 2; }
    // A layer that only covers the front leaves the back view as it is.
    // An optional shape name clips the lining to a smaller cut on the same fitted surface.
    void add(const Silhouette& layer, unsigned int color, bool cloth, bool front = false, const char* shape = nullptr,
             bool solid = true);
    // Coverage, relief, depth and presence on top, the colour of the outermost layer below.
    Image image();

  private:
    struct Texel {
        float depth = -1, coverage = 0, relief = 0, present = 0;
        Vector3 color{};
        float rank = -1;
    };
    struct Mask {
        int kind = 0;
        float ax = 0, ay = 0, minY = 0, height = 1;
        bool inside(float wx, float wy, int view) const;
    };
    static Mask measure(const Silhouette& layer, const char* shape);
    void draw(const Vector3 (&corners)[3], const float (&relief)[3], Vector3 color, bool cloth, int view,
              const Mask& mask, bool solid);
    void spread(int view);
    void soften(int view);
    int mode = 0;
    std::vector<Texel> views[2];
};
} // namespace rpc
