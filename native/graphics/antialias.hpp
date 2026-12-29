#pragma once

#include <algorithm>

namespace rpc {
// How the finished picture loses its jagged edges, in the order of the settings menu.
enum class Antialias { off, fxaa, smaa, taa };

inline Antialias readAntialias(int level) {
    return Antialias(std::clamp(level, 0, int(Antialias::taa)));
}
} // namespace rpc
