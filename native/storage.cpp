#include "modules.hpp"

#include <SDL3/SDL.h>
#include <sol/sol.hpp>

#include <filesystem>
#include <optional>
#include <string>
#include <vector>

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

std::optional<std::string> readFile(const std::string& path, size_t limit) {
    SDL_PathInfo info;
    if (path.empty() || !SDL_GetPathInfo(path.c_str(), &info) || info.type != SDL_PATHTYPE_FILE ||
        info.size > limit)
        return std::nullopt;
    auto* stream = SDL_IOFromFile(path.c_str(), "rb");
    if (!stream) return std::nullopt;
    std::string value(size_t(info.size), '\0');
    const bool read = SDL_ReadIO(stream, value.data(), value.size()) == value.size() &&
                      SDL_GetIOSize(stream) == Sint64(info.size);
    if (!SDL_CloseIO(stream) || !read) return std::nullopt;
    return value;
}

std::optional<std::string> readEntry(const std::string& key) {
    return readFile(location(key), 4096);
}

bool replaceFile(const std::string& path, const std::string& value) {
    if (path.empty()) return false;
    const auto temporary = path + "." + std::to_string(SDL_GetPerformanceCounter()) + ".tmp";
    if (SDL_SaveFile(temporary.c_str(), value.data(), value.size()) &&
        SDL_RenamePath(temporary.c_str(), path.c_str()))
        return true;
    SDL_RemovePath(temporary.c_str());
    return false;
}

bool writeEntry(const std::string& key, const std::string& value) {
    return value.size() <= 4096 && replaceFile(location(key), value);
}

// Albums have their own bounded namespace. Only a missing album is safe to initialise as empty.
constexpr size_t albumLimit = 256 * 1024;
std::optional<std::string> readAlbum(const std::string& key) {
    const auto path = location("album-" + key);
    if (path.empty()) return std::nullopt;
    std::error_code error;
    const std::u8string utf8(path.begin(), path.end());
    if (!std::filesystem::exists(utf8, error) && !error) return std::string{};
    auto album = readFile(path, albumLimit);
    if (album && album->empty()) return std::nullopt;
    return album;
}

bool writeAlbum(const std::string& key, const std::string& value) {
    return !value.empty() && value.size() <= albumLimit && replaceFile(location("album-" + key), value);
}

// Refuse to overwrite edits made by a different tool since the document was opened.
bool updateText(const std::string& path, const std::string& previous, const std::string& value) {
    size_t size = 0;
    auto* bytes = static_cast<char*>(SDL_LoadFile(path.c_str(), &size));
    if (!bytes) return false;
    const bool unchanged = previous.size() == size && previous.compare(0, size, bytes, size) == 0;
    SDL_free(bytes);
    return unchanged && replaceFile(path, value);
}

sol::as_table_t<std::vector<std::string>> folders(const std::string& path) {
    std::vector<std::string> names;
    std::error_code error;
    for (const auto& entry : std::filesystem::directory_iterator(path, error)) {
        if (entry.is_directory(error)) names.push_back(entry.path().filename().string());
    }
    return sol::as_table(std::move(names));
}
} // namespace

void rpc::bindStorage(sol::state& lua) {
    lua.create_named_table("storage", "read", &readEntry, "write", &writeEntry, "updateText", &updateText,
                           "folders", &folders, "readAlbum", &readAlbum, "writeAlbum", &writeAlbum);
}
