#pragma once

#include <cstdint>
#include <cstdio>
#include <string>

// Where everything lies inside the directory of the baked world.
namespace rpc::world::names {
inline constexpr const char* index = "index";
inline constexpr const char* extras = "extras";
inline constexpr const char* lock = "lock";

// Everything that takes much room lies in these two directories.
inline constexpr const char* blocks = "blocks";
inline constexpr const char* models = "shared";

inline std::string block(const std::string& name) {
    return std::string(blocks) + "/" + name;
}

inline std::string shared(uint64_t digest) {
    char text[32];
    std::snprintf(text, sizeof(text), "shared/%016llx", static_cast<unsigned long long>(digest));
    return text;
}
} // namespace rpc::world::names
