#pragma once
#include "mesh.hpp"
#include <sol/sol.hpp>

namespace rpc::cloth {
void bind(sol::state& lua);
// Positional schema shared with games/linden/character/corvane/patterns.lua.
inline Pattern readPattern(const sol::table& row, int body) {
    auto value = [&](int i) {
        double n = row.get<double>(i);
        if (!std::isfinite(n)) throw std::invalid_argument("Invalid shirt measurement");
        return n;
    };
    return {row.get<int>("version"),
            body,
            row.get<int>("id"),
            {row.get<std::string>(1), value(2), value(3), value(4), value(5), value(6), value(7), value(8),
             value(9), value(10), value(11), value(12)}};
}
} // namespace rpc::cloth
