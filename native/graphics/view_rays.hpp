#pragma once

#include "post_camera.hpp"

namespace rpc {
// World rays through the picture, one metre deep, and the two terms that turn stored depth into metres.
struct ViewRays {
    Vector3 right, up, forward;
    Vector2 depth;

    explicit ViewRays(const PostCamera& camera) {
        const auto& lens = camera.projection;
        const auto world = MatrixTranspose(camera.rotation);
        right = Vector3Transform({1 / lens.m0, 0, 0}, world);
        up = Vector3Transform({0, 1 / lens.m5, 0}, world);
        forward = Vector3Transform({lens.m8 / lens.m0, lens.m9 / lens.m5, -1}, world);
        depth = {lens.m14, lens.m10};
    }
};
} // namespace rpc
