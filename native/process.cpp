#include "modules.hpp"

#include <SDL3/SDL.h>
#include <sol/sol.hpp>

#include <memory>
#include <optional>
#include <stdexcept>
#include <vector>

namespace {
class Child {
  public:
    explicit Child(const std::vector<std::string>& arguments) {
        const auto executable = std::string(SDL_GetBasePath()) + RPC_EXECUTABLE;
        std::vector<const char*> args{executable.c_str()};
        for (const auto& value : arguments)
            args.push_back(value.c_str());
        args.push_back(nullptr);
        process = SDL_CreateProcess(args.data(), false);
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

  private:
    SDL_Process* process;
};
} // namespace

void rpc::bindProcess(sol::state& lua) {
    auto process = lua.create_named_table("process");
    process.new_usertype<Child>("Child", sol::no_constructor, "status", &Child::status);
    process.set_function("start", [](sol::as_table_t<std::vector<std::string>> args) {
        return std::make_unique<Child>(args.value());
    });
}
