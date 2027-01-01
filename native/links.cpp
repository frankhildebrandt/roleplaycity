#include "modules.hpp"

#include <SDL3/SDL.h>
#include <sol/sol.hpp>

#include <algorithm>
#include <initializer_list>
#include <string_view>

namespace {
struct Page {
    std::string_view name;
    const char* address;
};

// The only pages the game opens. Lua names one of them, so neither a package nor the server can choose an address.
constexpr Page pages[] = {
    {"discord", "https://discord.com/channels/1586801568580243590/1586809082642440293"},
    {"issues", "https://github.com/frankhildebrandt/roleplaycity/issues"},
};
static_assert(std::ranges::all_of(pages, [](const Page& page) {
    return std::string_view(page.address).starts_with("https://");
}));

// Only somebody who plays may reach the browser. Tests, previews and the laboratory click on everything.
constexpr bool played(std::string_view mode) {
    return mode == "play" || mode == "client";
}
static_assert(played("play") && played("client"));
static_assert(std::ranges::none_of(std::initializer_list<std::string_view>{"test", "check3d", "check", "pair", "labor", "workshop",
                                                                           "checkpack", "server", ""},
                                   played));

const char* address(std::string_view name) {
    const auto page = std::ranges::find(pages, name, &Page::name);
    return page == std::end(pages) ? nullptr : page->address;
}

// Hand the page to the browser. Without one its address goes to the clipboard.
const char* visit(std::string_view name) {
    const char* page = address(name);
    if (SDL_OpenURL(page)) return "opened";
    return SDL_SetClipboardText(page) ? "copied" : nullptr;
}
} // namespace

void rpc::bindLinks(sol::state& lua, std::string_view mode) {
    const bool live = played(mode);
    auto links = lua.create_named_table("links");
    links.set_function("address", &address);
    links["live"] = live;
    links.set_function("visit", [live](std::string_view name) -> const char* {
        if (!address(name)) return nullptr;
        return live ? visit(name) : "held";
    });
}
