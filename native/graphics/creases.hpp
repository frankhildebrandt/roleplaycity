#pragma once

#include <raylib.h>

#include <array>

namespace rpc {
class Pose;

// A place where cloth gathers when a joint bends. Everything is measured on the figure before it is posed.
struct Crease {
    Vector4 pivot;      // the joint
    Vector4 axis;       // along the sleeve or leg, folds run across it
    Vector4 bend;       // the side that gets shorter, as long as the folds are strong; twist of the waist
};

// Shoulder, elbow, hip and knee of the left side, then of the right one, and the waist. See shaders/folds.glsl.
using Creases = std::array<Crease, 9>;
Creases creases(Pose& pose);
} // namespace rpc
