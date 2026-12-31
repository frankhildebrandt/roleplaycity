#include "bakery.hpp"
#include "block.hpp"
#include "digest.hpp"
#include "names.hpp"
#include "shared.hpp"

#include <array>
#include <system_error>
#include <utility>

namespace rpc::world {
namespace {
// Leave the player some room on the disk.
constexpr std::uintmax_t reserve = 5ull * 1024 * 1024 * 1024;

std::filesystem::path prepared(std::filesystem::path directory) {
    std::error_code error;
    std::filesystem::create_directories(directory, error);
    return directory;
}
} // namespace

Bakery::Bakery(std::filesystem::path root, const std::filesystem::path& shipped, uint32_t blocks)
    : directory(prepared(std::move(root))), blocks(blocks), lock(directory / names::lock) {
    if (!lock) return;
    release = index.open(shipped) && index.size() == blocks;
    if (!release && (!index.open(directory / names::index, true) || index.size() != blocks)) index = {};
}

bool Bakery::fresh(const std::string& name, uint32_t block) const {
    const auto expected = index.label(block);
    return expected && Block::label(directory / name) == expected;
}

// Shared models are named after their content, so an old block never meets a new tree. What a model needs itself goes first.
bool Bakery::share(uint64_t digest) {
    if (stored.contains(digest)) return true;
    const auto& part = shared::part(digest);
    for (const auto& plant : part.plants)
        if (!share(plant.digest)) return false;
    for (const auto model : part.models)
        if (!share(model)) return false;
    const auto path = directory / names::shared(digest);
    const std::array content{part.pack()};
    if (Block::label(path) != digest && !Block::write(path, digest, content)) return false;
    stored.insert(digest);
    return true;
}

Bakery::Outcome Bakery::finish(const std::string& name, uint32_t block, const Bundle& content) {
    const auto expected = release ? index.label(block) : content.label();
    const auto path = directory / name;
    const bool same = Block::label(path) == expected;
    if (!same) {
        std::error_code error;
        const auto room = std::filesystem::space(directory, error);
        if (error || room.available < reserve) return Outcome::failed;
    }
    // A block on the disk must never refer to a model that is missing.
    for (const auto digest : content.shared)
        if (!share(digest)) return Outcome::failed;
    if (!same && !Block::write(path, expected, content.parts)) return Outcome::failed;
    if (!release && !index.label(block, expected)) return Outcome::failed;
    return same ? Outcome::kept : Outcome::written;
}
} // namespace rpc::world
