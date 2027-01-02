#include "modules.hpp"

#include <enet/enet.h>
#ifndef RPC_DEDICATED
#include <SDL3/SDL.h>
#endif
#include <sol/sol.hpp>

#include <chrono>
#include <csignal>
#include <cstdint>
#include <cstring>
#include <filesystem>
#include <iostream>
#include <stdexcept>
#include <string>
#include <thread>

namespace {
namespace fs = std::filesystem;
using Seconds = std::chrono::duration<double>;
const auto started = std::chrono::steady_clock::now();
volatile std::sig_atomic_t stopping = 0;

void requestShutdown(int) {
    stopping = 1;
}

// Only server processes opt in. Never call Lua or the filesystem from a signal handler.
void watchShutdown() {
    std::signal(SIGINT, requestShutdown);
    std::signal(SIGTERM, requestShutdown);
}

bool replacePath(const std::string& from, const std::string& to) {
    std::error_code error;
    fs::rename(from, to, error);
    return !error;
}

bool ensureDirectory(const std::string& path) {
    std::error_code error;
    fs::create_directories(path, error);
    return !error && fs::is_directory(path, error);
}

// The names of the plain files in a directory, in no order. Nothing if it cannot be read.
sol::optional<sol::table> listFiles(const std::string& path, sol::this_state state) {
    sol::table names = sol::state_view(state).create_table();
    std::error_code error;
    fs::directory_iterator entry(path, error), end;
    while (!error && entry != end) {
        if (entry->is_regular_file(error)) names.add(entry->path().filename().string());
        if (!error) entry.increment(error);
    }
    if (error) return sol::nullopt;
    return names;
}

double elapsedSeconds() {
    return Seconds(std::chrono::steady_clock::now() - started).count();
}

double unixSeconds() {
    return Seconds(std::chrono::system_clock::now().time_since_epoch()).count();
}

void sleepFor(std::uint32_t milliseconds) {
    std::this_thread::sleep_for(std::chrono::milliseconds(milliseconds));
}

// Prefer the resources shipped beside the executable or above its build directory.
void locateResources([[maybe_unused]] const char* executable) {
#ifdef RPC_DEDICATED
    auto directory = fs::absolute(executable).parent_path();
#else
    const auto* base = SDL_GetBasePath();
    if (!base) throw std::runtime_error(SDL_GetError());
    const std::u8string utf8(base, base + std::strlen(base));
    auto directory = fs::path(utf8).parent_path();
#endif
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
    locateResources(argv[0]);
    sol::state lua;
    lua.open_libraries(sol::lib::base, sol::lib::package, sol::lib::table, sol::lib::string, sol::lib::math,
                       sol::lib::bit32, sol::lib::jit, sol::lib::os, sol::lib::io, sol::lib::debug);
    auto arguments = lua.create_named_table("arg");
    for (int i = 0; i < argc; ++i) {
        arguments[i] = argv[i];
    }
    lua.create_named_table("clock", "now", &elapsedSeconds, "unix", &unixSeconds, "sleep", &sleepFor,
                           "watchShutdown", &watchShutdown, "stopping", [] { return stopping != 0; });
    lua["os"]["replace"] = &replacePath;
    lua["os"]["ensureDirectory"] = &ensureDirectory;
    lua["os"]["files"] = &listFiles;
    rpc::bindTransport(lua);
    rpc::bindCodec(lua);
    rpc::bindPhysics(lua);
#ifdef RPC_DEDICATED
    rpc::bindPicturePipe(lua);
    rpc::bindDatabase(lua);
    lua["dedicated"] = true;
#else
    rpc::bindProcess(lua);
    rpc::bindStorage(lua);
    rpc::bindAudio(lua);
    rpc::bindEffects(lua);
    rpc::bindWindow(lua);
    rpc::bindLinks(lua, argc > 1 ? argv[1] : "play");
    rpc::bindOverlay(lua);
    rpc::bindGeometry(lua);
    rpc::bindRig(lua);
    rpc::bindRenderer(lua);
#endif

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
#ifndef RPC_DEDICATED
    rpc::closeWindow();
    SDL_Quit();
#endif
    enet_deinitialize();
    return status;
}
