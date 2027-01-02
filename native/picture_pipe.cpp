#include "modules.hpp"

#ifndef _WIN32
#include <sol/sol.hpp>

#include <arpa/inet.h>
#include <fcntl.h>
#include <sys/socket.h>
#include <sys/un.h>
#include <unistd.h>

#include <cerrno>
#include <cstdlib>
#include <cstring>
#include <memory>
#include <string>
#include <utility>

namespace {
// The game only sees a private local socket. Neither Discord credentials nor
// channel names are part of the game protocol. No I/O may stall the simulation.
class LocalPipe {
    const char* path;
    size_t limit;
    int fd{-1};
    std::string outgoing, reply;
    size_t position{};

  public:
    LocalPipe(const char* variable, const char* standard, size_t limit) : path(std::getenv(variable)), limit(limit) {
        if (!path) path = standard;
    }
    LocalPipe(const LocalPipe&) = delete;
    LocalPipe& operator=(const LocalPipe&) = delete;
    ~LocalPipe() { reset(); }

    void reset() {
        if (fd >= 0) close(std::exchange(fd, -1));
        outgoing.clear();
        reply.clear();
        position = 0;
    }

    bool begin(std::string request) {
        if (fd >= 0 || request.empty() || request.size() > limit) return false;
        sockaddr_un address{};
        address.sun_family = AF_UNIX;
        if (*path != '/' || std::strlen(path) >= sizeof(address.sun_path)) return false;
        std::memcpy(address.sun_path, path, std::strlen(path) + 1);
        fd = socket(AF_UNIX, SOCK_STREAM, 0);
        if (fd < 0) return false;
        if (fcntl(fd, F_SETFL, O_NONBLOCK) < 0 ||
            connect(fd, reinterpret_cast<sockaddr*>(&address), sizeof(address)) < 0) {
            reset();
            return false;
        }
        const auto size = htonl(static_cast<uint32_t>(request.size()));
        outgoing.assign(reinterpret_cast<const char*>(&size), sizeof(size));
        outgoing += request;
        return true;
    }

    // An empty result means pending. Once all bytes have left the socket,
    // a lost reply has an uncertain outcome and must not trigger another post.
    std::string poll() {
        if (fd < 0) return "offline";
        if (position < outgoing.size()) {
            const auto sent = send(fd, outgoing.data() + position, outgoing.size() - position, MSG_NOSIGNAL);
            if (sent < 0) return waiting() ? "" : "offline";
            position += static_cast<size_t>(sent);
            if (position < outgoing.size()) return "";
        }
        char buffer[16];
        const auto n = recv(fd, buffer, sizeof(buffer), 0);
        if (n < 0) return waiting() ? "" : "unknown";
        if (n == 0) return reply.empty() ? "unknown" : reply;
        reply.append(buffer, static_cast<size_t>(n));
        return reply.size() >= sizeof(buffer) ? "unknown" : "";
    }

  private:
    static bool waiting() { return errno == EINTR || errno == EAGAIN || errno == EWOULDBLOCK; }
};
} // namespace

void rpc::bindPicturePipe(sol::state& lua) {
    sol::table net = lua["net"];
    net.new_usertype<LocalPipe>("LocalPipe", sol::no_constructor, "begin", &LocalPipe::begin,
                               "poll", &LocalPipe::poll, "reset", &LocalPipe::reset);
    net.set_function("pictures", [] {
        return std::make_unique<LocalPipe>("RPC_PICTURE_SOCKET", "/run/roleplaycity-pictures.sock", 1536 * 1024);
    });
    // The gateway resolves both names, checks the officer's role again and asks the bot.
    net.set_function("grants", [] {
        return std::make_unique<LocalPipe>("RPC_GRANT_SOCKET", "/run/roleplaycity-sessions/grant.sock", 64);
    });
    // Events for the team. The gateway adds the accounts and hands them to the bot.
    net.set_function("journal", [] {
        return std::make_unique<LocalPipe>("RPC_JOURNAL_SOCKET", "/run/roleplaycity-sessions/journal.sock",
                                           (1536 + 64) * 1024);
    });
}
#else
void rpc::bindPicturePipe(sol::state&) {}
#endif
