#pragma once

#include <raylib.h>
#include <raymath.h>

namespace rpc {
inline Matrix placement(float x, float y, float z, float yaw, float pitch, float roll) {
    auto model = MatrixMultiply(MatrixRotateZ(roll), MatrixRotateX(pitch));
    model = MatrixMultiply(model, MatrixRotateY(yaw));
    model.m12 = x;
    model.m13 = y;
    model.m14 = z;
    return model;
}

// Put the near plane at one and the far plane at zero. Form the small depth coefficients
// directly, before rounding to float, so a millimetre of relief survives across the street.
inline Matrix reversedPerspective(double fovy, double aspect, double nearPlane, double farPlane) {
    auto projection = MatrixPerspective(fovy, aspect, nearPlane, farPlane);
    projection.m10 = static_cast<float>(nearPlane / (farPlane - nearPlane));
    projection.m14 = static_cast<float>(nearPlane * farPlane / (farPlane - nearPlane));
    return projection;
}

// Kilometres from the origin a float only resolves a quarter of a millimetre. That is too coarse for a
// direction between two close points, so take it from the exact numbers and put the target far away.
inline Camera3D aim(double x, double y, double z, double tx, double ty, double tz, float fov) {
    const auto narrow = [](double value) { return static_cast<float>(value); };
    const Vector3 eye{narrow(x), narrow(y), narrow(z)};
    const auto forward = Vector3Normalize({narrow(tx - x), narrow(ty - y), narrow(tz - z)});
    return {eye, eye + forward * 1000, {0, 1, 0}, fov, CAMERA_PERSPECTIVE};
}

} // namespace rpc
