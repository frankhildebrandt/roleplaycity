#pragma once

#include "camera.hpp"

#include <algorithm>
#include <cmath>
#include <utility>

namespace rpc {
// An upright mirror on a wall. A mirrored camera behind the wall draws only the part of the picture that the glass
// covers, so the image is as fine as the scene around it.
struct LookingGlass {
    Vector2 normal;                 // level direction into the room, x and z
    float depth;                    // metres between the camera and the glass
    float left, right, bottom, top; // the covered part of the picture, from -1 to 1
    float strength;                 // share of the image, the rest stays with the painted surface

    // The plane for positions relative to a camera that stands before the glass, or behind it.
    Vector4 plane(float share, bool behind) const {
        return {normal.x, normal.y, behind ? depth : -depth, share};
    }

    // Center and half the size of the covered part.
    Vector4 opening() const {
        return {(left + right) / 2, (bottom + top) / 2, (right - left) / 2, (top - bottom) / 2};
    }

    // Mirroring swaps left and right. A shift by a part of a pixel lets collected frames smooth the image too.
    Matrix crop(const Matrix& projection, Vector2 shift) const {
        const auto part = opening();
        return MatrixMultiply(MatrixMultiply(projection, MatrixTranslate(part.x + shift.x, shift.y - part.y, 0)),
                              MatrixScale(1 / part.z, 1 / part.w, 1));
    }

    // Enough pixels for a scene of this size. Coarse steps keep the picture while the camera turns.
    std::pair<int, int> pixels(float width, float height, int widest) const {
        const auto count = [&](float length) {
            return std::min(int(std::exp2(std::ceil(2 * std::log2(std::max(length, 64.0f))) / 2)), widest);
        };
        return {count(width * (right - left) / 2), count(height * (top - bottom) / 2)};
    }
};
} // namespace rpc
