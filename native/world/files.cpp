#include "files.hpp"

#include <system_error>

#ifdef _WIN32
#include <windows.h>
#else
#include <fcntl.h>
#include <sys/file.h>
#include <sys/resource.h>
#include <unistd.h>
#endif
#ifdef __APPLE__
#include <pthread/qos.h>
#endif

namespace rpc::world {
namespace fs = std::filesystem;

File open(const fs::path& path, const char* mode) {
#ifdef _WIN32
    const std::string text(mode);
    File file(_wfopen(path.c_str(), std::wstring(text.begin(), text.end()).c_str()));
#else
    File file(std::fopen(path.c_str(), mode));
#endif
    if (file) std::setvbuf(file.get(), nullptr, _IONBF, 0);
    return file;
}

std::optional<Bytes> readFile(const fs::path& path, std::size_t limit) {
    std::error_code error;
    const auto size = fs::file_size(path, error);
    if (error || size > limit) return std::nullopt;
    const auto file = open(path, "rb");
    Bytes data(static_cast<std::size_t>(size));
    if (!file || std::fread(data.data(), 1, data.size(), file.get()) != data.size()) return std::nullopt;
    return data;
}

bool replaceFile(const fs::path& path, std::span<const std::byte> data) {
    std::error_code error;
    fs::create_directories(path.parent_path(), error);
    auto temporary = path;
    temporary += ".tmp";
    auto file = open(temporary, "wb");
    bool complete = file && std::fwrite(data.data(), 1, data.size(), file.get()) == data.size();
    if (file && std::fclose(file.release()) != 0) complete = false;
    if (complete) {
        fs::rename(temporary, path, error);
        if (!error) return true;
    }
    fs::remove(temporary, error);
    return false;
}

bool roomFor(const fs::path& directory, std::uintmax_t bytes, std::uintmax_t reserve) {
    std::error_code error;
    const auto room = fs::space(directory, error);
    return !error && room.available >= reserve + bytes;
}

#ifdef _WIN32
Lock::Lock(const fs::path& path) {
    const auto file = CreateFileW(path.c_str(), GENERIC_WRITE, 0, nullptr, OPEN_ALWAYS, FILE_ATTRIBUTE_NORMAL, nullptr);
    held = file != INVALID_HANDLE_VALUE;
    handle = reinterpret_cast<std::intptr_t>(file);
}

Lock::~Lock() {
    if (held) CloseHandle(reinterpret_cast<HANDLE>(handle));
}

void yieldToGame() {
    SetPriorityClass(GetCurrentProcess(), BELOW_NORMAL_PRIORITY_CLASS);
}
#else
Lock::Lock(const fs::path& path) {
    handle = ::open(path.c_str(), O_RDWR | O_CREAT | O_CLOEXEC, 0600);
    held = handle >= 0 && ::flock(static_cast<int>(handle), LOCK_EX | LOCK_NB) == 0;
}

Lock::~Lock() {
    if (handle >= 0) ::close(static_cast<int>(handle));
}

void yieldToGame() {
    ::setpriority(PRIO_PROCESS, 0, 10);
#ifdef __APPLE__
    pthread_set_qos_class_self_np(QOS_CLASS_UTILITY, 0);
#endif
}
#endif
} // namespace rpc::world
