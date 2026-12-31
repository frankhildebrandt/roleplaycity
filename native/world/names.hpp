#pragma once

#include <cstdint>
#include <cstdio>
#include <string>

// Where everything lies inside the directory of the baked world.
namespace rpc::world::names {
inline constexpr const char* index = "index";
inline constexpr const char* lock = "lock";

inline std::string shared(uint64_t digest) {
    char text[32];
    std::snprintf(text, sizeof(text), "shared/%016llx", static_cast<unsigned long long>(digest));
    return text;
}
} // namespace rpc::world::names
