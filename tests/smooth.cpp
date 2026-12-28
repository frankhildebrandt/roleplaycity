#include "graphics/smooth.hpp"

#include <array>
#include <stdexcept>

namespace {
void require(bool ok) {
    if (!ok) throw std::runtime_error("Incorrect smoothing across adjoining panels");
}

const Vector3 front{0, 0, 1};
const Vector3 tilt{0, 0.5f, 0.8660254f};

// Two panels meeting at 30 degrees. The last panel touches only one corner.
struct Panels {
    std::array<Vector3, 9> points{{
        {}, {1, 0, 0}, {0, 1, 0},
        {1, 0, 0}, {0, 0, 0.000001f}, {0, -0.8660254f, 0.5f},
        {}, {-1, 0, 0}, {0, -1, 0}
    }};
    std::array<Color, 9> colors{};
    std::array<Vector3, 9> normals{front, front, front, tilt, tilt, tilt, front, front, front};

    void smooth(float angle, size_t from = 0) {
        rpc::smooth::apply(points, normals, colors, angle, from);
    }
};
} // namespace

int main() {
    Panels curved;
    curved.smooth(34);
    const auto bisector = Vector3Normalize(front + tilt);
    for (auto i : {0, 1, 3, 4}) require(Vector3Equals(curved.normals[i], bisector));
    require(Vector3Equals(curved.normals[6], front));
    require(Vector3Equals(curved.normals[5], tilt));

    Panels seam;
    seam.smooth(29);
    seam.smooth(40, 1);
    seam.colors[3] = seam.colors[4] = seam.colors[5] = WHITE;
    seam.smooth(40);
    require(Vector3Equals(seam.normals[0], front) && Vector3Equals(seam.normals[4], tilt));

    Panels tube;
    tube.normals[5] = front;
    tube.smooth(75);
    require(Vector3Equals(tube.normals[1], front) && Vector3Equals(tube.normals[3], tilt));
    for (auto degrees : {-1.f, 91.f, std::nanf("")}) {
        try {
            tube.smooth(degrees);
            require(false);
        } catch (const std::invalid_argument&) {}
    }
}
