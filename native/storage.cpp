#include "modules.hpp"

#include <SDL3/SDL.h>
#include <sol/sol.hpp>

#include <optional>
#include <string>

namespace {
std::string location(const std::string& key) {
    if (key.empty() || key.size() > 96 ||
        key.find_first_not_of("abcdefghijklmnopqrstuvwxyz0123456789-") != std::string::npos)
        throw std::invalid_argument("Invalid profile key");
    auto* directory = SDL_GetPrefPath("", "RoleplayCity");
    if (!directory) return {};
    std::string path(directory);
    SDL_free(directory);
    return path + "profile-" + key + ".txt";
}

std::optional<std::string> readEntry(const std::string& key) {
    const auto path = location(key);
    SDL_PathInfo info;
    if (path.empty() || !SDL_GetPathInfo(path.c_str(), &info) || info.size > 4096) return std::nullopt;
    size_t size;
    auto* contents = static_cast<char*>(SDL_LoadFile(path.c_str(), &size));
    if (!contents) return std::nullopt;
    std::string value(contents, size);
    SDL_free(contents);
    return value;
}

bool writeEntry(const std::string& key, const std::string& value) {
    const auto path = location(key);
    if (path.empty() || value.size() > 4096) return false;
    const auto temporary = path + "." + std::to_string(SDL_GetPerformanceCounter()) + ".tmp";
    if (SDL_SaveFile(temporary.c_str(), value.data(), value.size()) &&
        SDL_RenamePath(temporary.c_str(), path.c_str()))
        return true;
    SDL_RemovePath(temporary.c_str());
    return false;
}
} // namespace

void rpc::bindStorage(sol::state& lua) {
    lua.create_named_table("storage", "read", &readEntry, "write", &writeEntry);
}
