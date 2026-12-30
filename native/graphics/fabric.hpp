#pragma once

#include <raylib.h>

namespace rpc {
// How the cloth of a part behaves: side, trail and twist of whatever hangs loose, then depth and width in metres of the
// folds at bent joints.
struct Fabric {
    Vector3 motion{};
    Vector2 folds{};
};
} // namespace rpc
