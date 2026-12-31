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
class Labels {
  public:
    Labels(std::filesystem::path shipped, std::filesystem::path local) : shipped(std::move(shipped)), local(std::move(local)) {}

    // The file of the release never changes, so one look at it is enough. Try the other one again until it fits. Only the
    // baker writes, and it clears away what an older world has left.
    void look(bool writable = false);
    // Whether anything speaks for this very world.
    explicit operator bool() const { return release || own; }

    // Name the sources that the generator of this computer has used so far. Without any index, start one.
    bool describe(const std::vector<std::string>& sources, uint32_t blocks);
    // Zero stands for unknown.
    uint64_t of(uint32_t block);
    // Remember what the generator of this computer has built.
    bool learn(uint32_t block, uint64_t label);

  private:
    const std::filesystem::path shipped, local;
    Index release, own;
    bool first = true;
};
} // namespace rpc::world
