#include "status.hpp"

#ifdef _WIN32
#include <windows.h>
#else
#include <cerrno>
#include <poll.h>
#include <unistd.h>
#endif

namespace {
// Only read bytes already available from the launcher's pipe, even when a line is incomplete.
int readAvailable(char* buffer, int capacity) {
#ifdef _WIN32
    const auto input = GetStdHandle(STD_INPUT_HANDLE);
    DWORD available = 0;
    if (!PeekNamedPipe(input, nullptr, 0, nullptr, &available, nullptr)) return -1;
    if (!available) return 0;
    DWORD size = 0;
    if (!ReadFile(input, buffer, capacity, &size, nullptr)) return -1;
    return static_cast<int>(size);
#else
    pollfd input{STDIN_FILENO, POLLIN, 0};
    const int ready = poll(&input, 1, 0);
    if (ready <= 0) return ready == -1 && errno != EINTR ? -1 : 0;
    const auto size = read(STDIN_FILENO, buffer, capacity);
    if (size == -1 && errno == EINTR) return 0;
    return size > 0 ? static_cast<int>(size) : -1;
#endif
}
} // namespace

namespace launcher {
bool Channel::poll(Status& status) {
    char buffer[8192];
    const int size = readAvailable(buffer, sizeof(buffer));
    if (size < 0) return false;
    if (size == 0) return true;
    pending.append(buffer, size);
    size_t start = 0;
    for (;;) {
        const auto end = pending.find('\n', start);
        if (end == pending.npos) break;
        if (!status.read(std::string_view(pending).substr(start, end - start))) return false;
        if (status.phase == Phase::exit) return false;
        start = end + 1;
    }
    pending.erase(0, start);
    return pending.size() < sizeof(buffer);
}

bool Channel::send(std::string_view command) {
    const auto line = std::string(command) + '\n';
#ifdef _WIN32
    DWORD size = 0;
    return WriteFile(GetStdHandle(STD_OUTPUT_HANDLE), line.data(), static_cast<DWORD>(line.size()), &size,
                     nullptr) &&
           size == line.size();
#else
    return write(STDOUT_FILENO, line.data(), line.size()) == static_cast<ssize_t>(line.size());
#endif
}
} // namespace launcher
