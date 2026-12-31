#pragma once

#include "files.hpp"

#include <cstdint>
#include <filesystem>
#include <map>
#include <string>
#include <vector>

namespace rpc::world {
// The label that each block of the world should have, and the source files this follows from. It only speaks for a game
// whose sources are the same byte for byte.
class Index {
  public:
    // Compare the listed sources in the working directory. False if the file is missing or describes another world.
    bool open(const std::filesystem::path& path, bool writable = false);
    // The sources in a file, even if it describes another world.
    static std::vector<std::string> listed(const std::filesystem::path& path);
    // Keep the first look at each of these sources. Whoever edits one later must not vouch for labels that came before.
    void look(const std::vector<std::string>& sources);
    // Start afresh for these sources and those looked at before. All labels are unknown.
    bool create(const std::filesystem::path& path, const std::vector<std::string>& sources, uint32_t blocks);
    // Add the sources that have turned up since. The labels found so far stay valid, even if this fails.
    bool describe(const std::vector<std::string>& sources);
    // Whether the file names every source looked at. Until then it takes no more labels.
    bool complete() const { return stamp && listing == names.size(); }

    // Forget everything and let go of the file.
    void close();

    explicit operator bool() const { return stamp != 0; }
    bool knows(const std::string& source) const { return contents.contains(source); }
    // The bytes that the file takes with all sources looked at.
    std::size_t extent(uint32_t blocks) const;
    uint32_t size() const { return blocks; }
    const std::vector<std::string>& sources() const { return names; }
    // Zero stands for unknown. Once another process has rewritten the head of the file, this index has to be opened again.
    uint64_t label(uint32_t block);
    bool label(uint32_t block, uint64_t value);

  private:
    struct Head;
    static bool parse(std::FILE* file, Head& head, std::vector<std::string>& names);
    bool read(const std::filesystem::path& path, bool writable);
    bool at(std::size_t offset) const;
    Head head() const;
    uint64_t sum() const;

    File file;
    uint64_t stamp = 0;
    uint32_t blocks = 0;
    std::map<std::string, uint64_t> contents;
    std::vector<std::string> names; // in the order of their first look
    std::size_t listing = 0;        // so many of them are in the file
};
} // namespace rpc::world
