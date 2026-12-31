#pragma once

#include "bundle.hpp"
#include "files.hpp"
#include "index.hpp"
#include "names.hpp"

#include <cstdint>
#include <filesystem>
#include <optional>
#include <set>
#include <span>
#include <string>
#include <vector>

namespace rpc::world {
// Turns the meshes that Lua builds into files. Lives in a process of its own.
class Bakery {
  public:
    // The files may take this many bytes together.
    Bakery(std::filesystem::path directory, const std::filesystem::path& shipped, uint32_t blocks,
           std::uintmax_t budget);

    // False if another process bakes here already or nothing can be written.
    explicit operator bool() const { return static_cast<bool>(lock); }
    // Whether an index for this very world exists. Without one, start a new one from the sources.
    bool informed() const { return static_cast<bool>(index); }
    bool begin(const std::vector<std::string>& sources) { return index.create(directory / names::index, sources, blocks); }
    bool describe(const std::vector<std::string>& sources) { return release || index.describe(sources); }

    // Whether the file of a block is the one this world needs.
    bool fresh(const std::string& name, uint32_t block) const;
    enum class Outcome { kept, written, failed };
    // Write a block unless its file already holds exactly this.
    Outcome finish(const std::string& name, uint32_t block, const Bundle& content);

  private:
    bool share(uint64_t digest);
    bool write(const std::filesystem::path& path, uint64_t label, std::span<const Bytes> parts);

    const std::filesystem::path directory;
    const uint32_t blocks;
    const std::uintmax_t budget;
    std::optional<std::uintmax_t> used; // counted before the first write
    Lock lock;
    Index index;
    bool release = false;
    std::set<uint64_t> stored;
};
} // namespace rpc::world
