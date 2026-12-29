#pragma once

#include <raylib.h>

#include "graphics/post_camera.hpp"

namespace rpc::gpu {
// Leads from the depth of a picture with this many rows to points in front of the eye, see view_points.glsl.
struct ViewPoints {
    Vector4 lens;
    Vector2 depth;
    float focal;

    ViewPoints(const PostCamera& camera, Uint32 rows)
        : lens{1 / camera.projection.m0, 1 / camera.projection.m5, camera.projection.m8 / camera.projection.m0,
               camera.projection.m9 / camera.projection.m5},
          depth{camera.projection.m14, camera.projection.m10}, focal(0.5f * camera.projection.m5 * float(rows)) {}
};
} // namespace rpc::gpu
