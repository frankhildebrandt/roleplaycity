#pragma once

#include "bytes.hpp"

#include <cstdint>
#include <cstdio>
#include <filesystem>
#include <memory>
#include <optional>
#include <span>
#include <string>

namespace rpc::world {
struct CloseFile {
    void operator()(std::FILE* file) const { std::fclose(file); }
};
using File = std::unique_ptr<std::FILE, CloseFile>;

// Open without a buffer of our own, as other processes may change the file meanwhile. Empty if that fails.
File open(const std::filesystem::path& path, const char* mode);
std::optional<Bytes> readFile(const std::filesystem::path& path, std::size_t limit);
// Readers see either the old file or the complete new one, even if the process dies halfway.
bool replaceFile(const std::filesystem::path& path, std::span<const std::byte> data);

// Leave the player some room on the disk.
inline constexpr std::uintmax_t defaultReserve = 5ull * 1024 * 1024 * 1024;
bool roomFor(const std::filesystem::path& directory, std::uintmax_t bytes, std::uintmax_t reserve);

// One process at a time may write to a directory. The system frees the lock when that process ends.
class Lock {
  public:
    explicit Lock(const std::filesystem::path& path);
    Lock(const Lock&) = delete;
    Lock& operator=(const Lock&) = delete;
    ~Lock();
    explicit operator bool() const { return held; }

  private:
    bool held = false;
    std::intptr_t handle = -1;
};

// Leave the processor to the game whenever it wants it.
void yieldToGame();
} // namespace rpc::world
