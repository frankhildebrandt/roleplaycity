#include "modules.hpp"

#include <SDL3/SDL.h>
#include <sol/sol.hpp>

#include <csignal>
#include <memory>
#include <optional>
#include <stdexcept>
#include <vector>

namespace {
class Child {
  public:
    // With a pipe the program can be told something while it runs. It learns from its end that we are gone.
    Child(const std::vector<std::string>& arguments, bool pipe) {
        const auto executable = std::string(SDL_GetBasePath()) + RPC_EXECUTABLE;
        std::vector<const char*> args{executable.c_str()};
        for (const auto& value : arguments)
            args.push_back(value.c_str());
        args.push_back(nullptr);
#ifndef _WIN32
        if (pipe) std::signal(SIGPIPE, SIG_IGN); // the program may end while we talk to it
#endif
        const auto properties = SDL_CreateProperties();
        SDL_SetPointerProperty(properties, SDL_PROP_PROCESS_CREATE_ARGS_POINTER, args.data());
        const auto input = pipe ? SDL_PROCESS_STDIO_APP : SDL_PROCESS_STDIO_NULL;
        SDL_SetNumberProperty(properties, SDL_PROP_PROCESS_CREATE_STDIN_NUMBER, input);
        process = SDL_CreateProcessWithProperties(properties);
        SDL_DestroyProperties(properties);
        if (!process) throw std::runtime_error(SDL_GetError());
    }

    Child(const Child&) = delete;
    Child& operator=(const Child&) = delete;

    ~Child() {
        if (!status() && SDL_KillProcess(process, true)) SDL_WaitProcess(process, true, nullptr);
        SDL_DestroyProcess(process);
    }

    std::optional<int> status() const {
        int code;
        if (SDL_WaitProcess(process, false, &code)) return code;
        return std::nullopt;
    }

    // The pipe has no buffer on our side. Flushing one fails on macOS and waits for the reader on Windows.
    bool write(const std::string& text) {
        auto* input = SDL_GetProcessInput(process);
        return input && !status() && SDL_WriteIO(input, text.data(), text.size()) == text.size();
    }

  private:
    SDL_Process* process;
};
} // namespace

void rpc::bindProcess(sol::state& lua) {
    auto process = lua.create_named_table("process");
    process.new_usertype<Child>("Child", sol::no_constructor, "status", &Child::status, "write", &Child::write);
    process.set_function("start", [](sol::as_table_t<std::vector<std::string>> args, sol::optional<bool> pipe) {
        return std::make_unique<Child>(args.value(), pipe.value_or(false));
    });
}
