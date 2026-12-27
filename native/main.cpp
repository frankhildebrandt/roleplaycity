#include "modules.hpp"

#include <enet/enet.h>
#include <SDL3/SDL.h>
#include <sol/sol.hpp>

#include <filesystem>
#include <iostream>

namespace {
int run(int argc, char** argv) {
    if (!std::filesystem::exists("engine/main.lua")) {
        std::filesystem::current_path(RPC_SOURCE_DIR);
    }
    sol::state lua;
    lua.open_libraries(sol::lib::base, sol::lib::package, sol::lib::table, sol::lib::string,
                       sol::lib::math, sol::lib::bit32, sol::lib::jit, sol::lib::os, sol::lib::io, sol::lib::debug);
    auto arguments = lua.create_named_table("arg");
    for (int i = 0; i < argc; ++i) {
        arguments[i] = argv[i];
    }
    lua.create_named_table("clock", "now", [] {
        return static_cast<double>(SDL_GetTicksNS()) / 1e9;
    }, "sleep", &SDL_Delay);
    rpc::bindTransport(lua);
    rpc::bindCodec(lua);
    rpc::bindAudio(lua);
    rpc::bindWindow(lua);
    rpc::bindOverlay(lua);
    rpc::bindGeometry(lua);
    rpc::bindRenderer(lua);

    auto result = lua.safe_script_file("engine/main.lua", sol::script_pass_on_error);
    if (!result.valid()) {
        const sol::error error = result;
        std::cerr << error.what() << '\n';
        return 1;
    }
    return 0;
}
}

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
