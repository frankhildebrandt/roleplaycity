#pragma once

#include "bytes.hpp"

#include <cstdint>
#include <filesystem>
#include <optional>
#include <span>

namespace rpc::world {
// All meshes of one square of the world in one file. The label names the world it belongs to, a digest guards each part.
class Block {
  public:
    static bool write(const std::filesystem::path& path, uint64_t label, std::span<const Bytes> parts);
    // The label of a file whose head is intact.
    static std::optional<uint64_t> label(const std::filesystem::path& path);

    enum class Result { found, absent, damaged };
    static Result read(const std::filesystem::path& path, uint64_t label, std::size_t part, Bytes& out);

  private:
    struct Slot {
        uint64_t digest;
        uint32_t offset, packed, size, reserved;
    };
    struct Head;
    static bool readHead(std::FILE* file, Head& head);
};
} // namespace rpc::world
