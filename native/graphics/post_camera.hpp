#pragma once

#include <raymath.h>
#ifndef RPC_GPU
#include <rlgl.h>
#endif

#include <cmath>

namespace rpc {
struct PostCamera {
    Vector3 eye;
    Matrix rotation, projection;

    // Keep the eye separate from the rotation and preserve the final lens shift.
    PostCamera(Vector3 position, Matrix view, Matrix perspective)
        : eye(position), rotation(view), projection(perspective) {
        rotation.m12 = rotation.m13 = rotation.m14 = 0;
    }

#ifndef RPC_GPU
    explicit PostCamera(Vector3 position)
        : PostCamera(position, rlGetMatrixModelview(), rlGetMatrixProjection()) {}
#endif

    Vector3 forward() const { return {-rotation.m2, -rotation.m6, -rotation.m10}; }

    // Skip stationary frames as well as cuts, stalls and discontinuous changes of the lens.
    bool hasMotion(const PostCamera& previous, float dt) const {
        const auto travel = Vector3DistanceSqr(eye, previous.eye);
        const auto turn = Vector3DistanceSqr(forward(), previous.forward());
        const auto zoom = std::abs(projection.m5 - previous.projection.m5);
        const auto shift = std::abs(projection.m8 - previous.projection.m8);
        if (travel == 0 && turn == 0 && zoom == 0 && shift == 0) return false;
        return dt > 0 && dt < 0.1f && travel < 4.0f && turn < 0.12f && zoom < 0.12f && shift < 0.1f;
    }

    // Work relative to the previous eye so large world coordinates do not cause pixel jitter.
    Matrix toPreviousClip(const PostCamera& previous) const {
        auto relative = MatrixTranspose(rotation);
        const auto shift = eye - previous.eye;
        relative.m12 = shift.x;
        relative.m13 = shift.y;
        relative.m14 = shift.z;
        return MatrixMultiply(MatrixMultiply(relative, previous.rotation), previous.projection);
    }
};
} // namespace rpc
