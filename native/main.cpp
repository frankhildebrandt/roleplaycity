#include "modules.hpp"

#include <enet/enet.h>
#include <SDL3/SDL.h>
#include <sol/sol.hpp>

#include <cstring>
#include <filesystem>
#include <iostream>

namespace {
namespace fs = std::filesystem;

double unixSeconds() {
    SDL_Time nanos;
    if (!SDL_GetCurrentTime(&nanos)) throw std::runtime_error(SDL_GetError());
    return static_cast<double>(nanos) / 1e9;
}

// Prefer the resources shipped beside the executable or above its build directory.
void locateResources() {
    const auto* base = SDL_GetBasePath();
    if (!base) throw std::runtime_error(SDL_GetError());
    const std::u8string utf8(base, base + std::strlen(base));
    auto directory = fs::path(utf8).parent_path();
    for (int level = 0; level < 3; ++level) {
        if (fs::is_regular_file(directory / "engine/main.lua")) {
            fs::current_path(directory);
            return;
        }
        directory = directory.parent_path();
    }
    if (!fs::is_regular_file("engine/main.lua")) {
        throw std::runtime_error("Run RoleplayCity from the project directory containing engine/main.lua");
    }
}

int run(int argc, char** argv) {
    locateResources();
    sol::state lua;
    lua.open_libraries(sol::lib::base, sol::lib::package, sol::lib::table, sol::lib::string, sol::lib::math,
                       sol::lib::bit32, sol::lib::jit, sol::lib::os, sol::lib::io, sol::lib::debug);
    auto arguments = lua.create_named_table("arg");
    for (int i = 0; i < argc; ++i) {
        arguments[i] = argv[i];
    }
    lua.create_named_table("clock", "now", [] { return static_cast<double>(SDL_GetTicksNS()) / 1e9; },
                           "unix", &unixSeconds, "sleep", &SDL_Delay);
    rpc::bindProcess(lua);
    rpc::bindStorage(lua);
    rpc::bindTransport(lua);
    rpc::bindCodec(lua);
    rpc::bindAudio(lua);
    rpc::bindWindow(lua);
    rpc::bindOverlay(lua);
    rpc::bindGeometry(lua);
    rpc::bindRig(lua);
    rpc::bindRenderer(lua);

    auto result = lua.safe_script_file("engine/main.lua", sol::script_pass_on_error);
    if (!result.valid()) {
        const sol::error error = result;
        std::cerr << error.what() << '\n';
        return 1;
    }
    return 0;
}
} // namespace

int main(int argc, char** argv) {
    if (enet_initialize() != 0) {
        std::cerr << "ENet initialization failed\n";
        return 1;
    }
    int status = 1;
    try {
        status = run(argc, argv);
    } catch (const std::exception& error) {
        std::cerr << error.what() << '\n';
    }
    rpc::closeWindow();
    SDL_Quit();
    enet_deinitialize();
    return status;
}
