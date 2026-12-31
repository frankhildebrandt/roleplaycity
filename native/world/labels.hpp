#pragma once

#include "index.hpp"

#include <cstdint>
#include <filesystem>
#include <string>
#include <vector>

namespace rpc::world {
// The labels that the files of this world should have. An index can come with the release and knows every block. What this
// computer has built itself counts more, as another processor may round a few numbers differently. That only holds for
// exactly the sources it was built from, so this computer keeps a list of its own.
//
// The generator may read a source here that the release does not list. The release cannot tell when that one changes, so
// from then on only the own index counts, until a release knows the source as well. A small file remembers these extras.
class Labels {
  public:
    // An index for another number of blocks belongs to another world. Only who writes has to know the number and the bytes
    // that must stay free.
    Labels(const std::filesystem::path& shipped, std::filesystem::path directory, uint32_t blocks = 0,
           std::uintmax_t reserve = 0)
        : shipped(shipped), directory(std::move(directory)), blocks(blocks), reserve(reserve) {}

    // The file of the release never changes, so one look at it is enough. Try the other one again until it fits. Only the
    // baker writes, and it clears away what an older world has left.
    void look(bool writable = false);
    // Whether anything speaks for this very world.
    explicit operator bool() const { return (release && trusted) || own; }

    // Name the sources that the generator of this computer has used so far. Without any index, start one.
    bool describe(const std::vector<std::string>& sources);
    // Zero stands for unknown.
    uint64_t of(uint32_t block);
    // Remember what the generator of this computer has built.
    bool learn(uint32_t block, uint64_t label);

  private:
    bool fits(const Index& index) const { return !blocks || index.size() == blocks; }
    // Those that the release does not list. None without a release.
    std::vector<std::string> beyond(const std::vector<std::string>& sources) const;
    bool distrust(const std::vector<std::string>& sources);
    bool start();

    const std::filesystem::path shipped, directory;
    const uint32_t blocks;
    const std::uintmax_t reserve;
    Index release, own;
    std::vector<std::string> extras;
    bool first = true, trusted = true;
};
} // namespace rpc::world
