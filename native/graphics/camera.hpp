#pragma once

#include <raylib.h>
#include <raymath.h>

namespace rpc {
inline Matrix placement(float x, float y, float z, float yaw, float pitch, float roll) {
    if (yaw == 0 && pitch == 0 && roll == 0) return MatrixTranslate(x, y, z);
    auto model = MatrixMultiply(MatrixRotateZ(roll), MatrixRotateX(pitch));
    model = MatrixMultiply(model, MatrixRotateY(yaw));
    model.m12 = x;
    model.m13 = y;
    model.m14 = z;
    return model;
}

// Subtract the shared render origin before casting, even when both positions
// are several kilometres from the centre of the island.
inline Vector3 relativeTo(Vector3 origin, double x, double y, double z) {
    return {static_cast<float>(x - origin.x), static_cast<float>(y - origin.y),
            static_cast<float>(z - origin.z)};
}

// Geometry and lettering use a float origin. Carry the remaining fraction
// of the eye position into the clip matrix once for the whole pass.
inline Matrix cameraClip(Matrix clip, Vector3 eyeOffset) {
    return MatrixMultiply(MatrixTranslate(-eyeOffset.x, -eyeOffset.y, -eyeOffset.z), clip);
}

// Put the near plane at one and the far plane at zero. Form the small depth coefficients
// directly, before rounding to float, so a millimetre of relief survives across the street.
inline void reverseDepth(Matrix& projection, double nearPlane, double farPlane) {
    projection.m10 = static_cast<float>(nearPlane / (farPlane - nearPlane));
    projection.m14 = static_cast<float>(nearPlane * farPlane / (farPlane - nearPlane));
}

inline Matrix reversedPerspective(double fovy, double aspect, double nearPlane, double farPlane) {
    auto projection = MatrixPerspective(fovy, aspect, nearPlane, farPlane);
    reverseDepth(projection, nearPlane, farPlane);
    return projection;
}

// Kilometres from the origin a float only resolves a quarter of a millimetre. That is too coarse for a
// direction between two close points, so take it from the exact numbers and put the target far away.
inline Camera3D aim(double x, double y, double z, double tx, double ty, double tz, float fov,
                    float roll = 0) {
    const auto narrow = [](double value) { return static_cast<float>(value); };
    const Vector3 eye{narrow(x), narrow(y), narrow(z)};
    const auto forward = Vector3Normalize({narrow(tx - x), narrow(ty - y), narrow(tz - z)});
    Vector3 up{0, 1, 0};
    if (roll != 0) up = Vector3RotateByAxisAngle(up, forward, roll);
    return {eye, eye + forward * 1000, up, fov, CAMERA_PERSPECTIVE};
}

} // namespace rpc
