#pragma once

#include "objects.hpp"
#include <sol/sol.hpp>

#include <stdexcept>
#include <vector>

namespace rpc {
// The common static case stays at five numbers per item. Only moving props use a quaternion.
inline void readPlacements(sol::stack_table values, bool tilted, std::vector<Placement>& out) {
    const auto count = values.size();
    const std::size_t stride = tilted ? 8 : 5;
    if (!count || count % stride) throw std::invalid_argument("Incomplete object transform");
    out.clear();
    out.reserve(count / stride);
    const auto get = [&](std::size_t i) { return values.raw_get<float>(i); };
    for (std::size_t i = 1; i <= count; i += stride) {
        const Vector3 position{get(i), get(i+1), get(i+2)};
        if (tilted)
            out.emplace_back(position, get(i+3), Quaternion{get(i+4), get(i+5), get(i+6), get(i+7)});
        else
            out.emplace_back(position, get(i+3), get(i+4));
    }
}
} // namespace rpc
