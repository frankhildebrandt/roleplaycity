#include "pattern.hpp"
#include "workshop.hpp"
#include <SDL3/SDL.h>

namespace rpc::cloth {
namespace {
std::filesystem::path directory() {
    if (auto* overridePath = SDL_getenv("RPC_CROP_CACHE"))
        return std::filesystem::path(reinterpret_cast<const char8_t*>(overridePath));
    auto* home = SDL_GetPrefPath("", "RoleplayCity");
    if (!home) return {};
    auto root = std::filesystem::path(reinterpret_cast<const char8_t*>(home));
    SDL_free(home);
    return root / "crop-cache";
}
} // namespace
void bind(sol::state& lua) {
    lua.new_usertype<Job>("CropJob", sol::no_constructor, "ready", &Job::ready);
    lua.new_usertype<Workshop>(
        "CropWorkshop", sol::no_constructor, "new",
        sol::factories([] { return std::make_unique<Workshop>(directory()); }), "request",
        [](Workshop& workshop, const sol::table& row, int body, const std::string& name, bool priority) {
            return workshop.request(readPattern(row, body), name, priority);
        },
        "load", &Workshop::load);
}
} // namespace rpc::cloth
