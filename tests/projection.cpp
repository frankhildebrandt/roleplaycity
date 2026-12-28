#include "graphics/camera.hpp"
#include "graphics/frustum.hpp"

#include <cmath>
#include <stdexcept>

namespace {
void require(bool ok) {
    if (!ok) throw std::runtime_error("Incorrect camera projection");
}

// Project eye-space distances, then apply the same inverse as the GPU lens.
void range(double nearPlane, double farPlane) {
    const auto p = rpc::reversedPerspective(1.0, 1.6, nearPlane, farPlane);
    const auto depth = [p](float d) { return (p.m14 - p.m10 * d) / d; };
    require(std::abs(depth(static_cast<float>(nearPlane)) - 1) < 1e-6f);
    require(std::abs(depth(static_cast<float>(farPlane))) < 1e-9f);
    for (float d : {1.f, 50.f, 100.f, 200.f, 500.f}) {
        require(depth(d) > depth(d + 0.001f));
        require(std::abs(d - p.m14 / (depth(d) + p.m10)) < 0.0001f);
    }

    // Check an oblique, eye-relative camera. The last plane is z = 0 for reversed depth.
    const auto forward = Vector3Normalize({-2, 1, -3});
    const auto view = MatrixLookAt({}, forward, {0, 1, 0});
    const rpc::Frustum frustum(MatrixMultiply(view, p), rpc::DepthRange::reversed);
    require(frustum.contains({forward * static_cast<float>(farPlane - 1), 0.1f}));
    require(!frustum.contains({forward * static_cast<float>(farPlane + 1), 0.1f}));
    require(frustum.contains({forward * static_cast<float>(farPlane + 1), 2}));
    require(!frustum.contains({forward * -8, 0.1f}));
}

// A following camera and its subject must advance together through float cell boundaries.
void tracking() {
    const auto projection = rpc::reversedPerspective(1.0, 1.6, 0.12, 7000);
    for (double sign : {-1., 1.}) {
        for (int step = 0; step < 64; ++step) {
            const double x = sign * 4412.865 + step * 0.000028;
            const double z = sign * 5180.573 + step * 0.000022;
            const Vector3 origin{static_cast<float>(x), 10, static_cast<float>(z)};
            const auto eye = rpc::relativeTo(origin, x, 10, z);
            const auto clip = rpc::cameraClip(projection, eye);
            const auto actor = rpc::relativeTo(origin, x + 0.15, 9.5, z - 2.8);
            const auto point = Vector3Transform(actor, clip);
            const float distance = -actor.z + clip.m15;
            require(std::abs(point.x - 0.15f * projection.m0) < 1e-6f);
            require(std::abs(distance - 2.8f) < 1e-6f);
        }
    }
}
} // namespace

int main() {
    tracking();
    range(0.12, 7000);
    range(0.01, 1000);

    // Standard shadow projection still keeps casters that extend past the near plane.
    const rpc::Frustum light(MatrixOrtho(-5, 5, -5, 5, 0.1, 90));
    require(light.contains({{0, 0, 1}, 0.5f}));
    require(!light.contains({{0, 0, -91}, 0.5f}));
}
