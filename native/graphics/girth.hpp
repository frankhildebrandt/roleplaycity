#pragma once

#include "rig.hpp"

#include <string>
#include <vector>

namespace rpc {
// Measure how far skin and cloth reach out from the line between two joints in the bind pose. Each row covers an even
// share of the stretch from "start" to "stop" along that line, each side an even share of the turn around it. The turn
// begins at the cross product of the line and the Z axis. Distances are in metres, zero where nothing is.
std::vector<float> girth(const Pose& pose, const std::vector<const SkinMesh*>& worn, const std::string& from,
                         const std::string& to, float start, float stop, int rows, int sides);
} // namespace rpc
