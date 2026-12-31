#include "bakery.hpp"
#include "block.hpp"
#include "digest.hpp"
#include "names.hpp"
#include "shared.hpp"

#include <algorithm>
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

std::uintmax_t sizeOf(const std::filesystem::path& file) {
    std::error_code error;
    const auto size = std::filesystem::file_size(file, error);
    return error ? 0 : size;
}

// Only look at our own files. The directory may hold others.
std::uintmax_t occupied(const std::filesystem::path& directory) {
    std::uintmax_t total = 0;
    for (const auto* part : {names::blocks, names::models}) {
        std::error_code error;
        for (std::filesystem::recursive_directory_iterator i(directory / part, error), end; !error && i != end;
             i.increment(error))
            if (i->is_regular_file(error)) total += sizeOf(i->path());
    }
    return total;
}
} // namespace

Bakery::Bakery(std::filesystem::path root, const std::filesystem::path& shipped, uint32_t blocks,
               std::uintmax_t budget)
    : directory(prepared(std::move(root))), blocks(blocks), budget(budget), lock(directory / names::lock),
      labels(shipped, directory / names::index) {
    if (lock) labels.look(true);
}

bool Bakery::fresh(const std::string& name, uint32_t block) {
    const auto expected = labels.of(block);
    return expected && Block::label(directory / names::block(name)) == expected;
}

// Decide by the final size, so the files never take more than allowed. What a new file replaces no longer counts, and
// a smaller one is always welcome.
bool Bakery::write(const std::filesystem::path& path, uint64_t label, std::span<const Bytes> parts) {
    if (!used) used = occupied(directory);
    std::error_code error;
    const auto room = std::filesystem::space(directory, error);
    const auto file = Block::pack(label, parts);
    const auto after = *used - std::min(*used, sizeOf(path)) + file.size();
    const bool fits = !error && room.available >= reserve + file.size() && (after <= budget || after <= *used);
    if (!fits || !replaceFile(path, file)) return false;
    used = after;
    return true;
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
    if (Block::label(path) != digest && !write(path, digest, content)) return false;
    stored.insert(digest);
    return true;
}

Bakery::Outcome Bakery::finish(const std::string& name, uint32_t block, const Bundle& content) {
    const auto label = content.label();
    const auto path = directory / names::block(name);
    const bool same = Block::label(path) == label;
    // A block on the disk must never refer to a model that is missing.
    for (const auto digest : content.shared)
        if (!share(digest)) return Outcome::failed;
    if (!same && !write(path, label, content.parts)) return Outcome::failed;
    if (!labels.learn(block, label)) return Outcome::failed;
    return same ? Outcome::kept : Outcome::written;
}
} // namespace rpc::world
