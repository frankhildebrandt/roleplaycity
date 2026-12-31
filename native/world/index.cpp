#include "index.hpp"
#include "digest.hpp"
#include "lines.hpp"

#include <cstring>

namespace rpc::world {
namespace {
constexpr uint64_t magic = 0x3158444943505200; // "\0RPCIDX1"
constexpr std::size_t largest = 16 * 1024 * 1024;
// Count up when labels from before may be wrong. Every client then compares its blocks once and keeps the right ones.
constexpr uint64_t rules = 2;

// A source that does not exist counts as well, because adding it can change the world.
uint64_t digestOf(const std::string& name) {
    const auto data = readFile(std::u8string(name.begin(), name.end()), largest);
    return data ? Digest().add(*data).value() : 0;
}
} // namespace

struct Index::Head {
    uint64_t magic, stamp;
    uint32_t blocks, sources;
};

void Index::look(const std::vector<std::string>& sources) {
    for (const auto& name : sources) {
        if (contents.contains(name)) continue;
        contents.emplace(name, digestOf(name));
        names.push_back(name);
    }
}

// Also covers the native code that builds shapes, see cmake/world_cache.cmake, and the rules by which labels come about.
uint64_t Index::sum() const {
    auto result = Digest().add(std::string(RPC_SHAPES)).add(rules);
    for (const auto& [name, content] : contents) result.add(name).add(content);
    return result.value();
}

// What the file starts with once it names all sources looked at.
Index::Head Index::head() const {
    return {magic, sum(), blocks, static_cast<uint32_t>(lines::join(names).size())};
}

bool Index::at(std::size_t offset) const {
    return std::fseek(file.get(), static_cast<long>(offset), SEEK_SET) == 0;
}

// False if this is no index. Whether it fits the present world is another question.
bool Index::parse(std::FILE* file, Head& head, std::vector<std::string>& names) {
    if (!file || std::fread(&head, sizeof(head), 1, file) != 1 || head.magic != magic || head.sources > largest)
        return false;
    std::string text(head.sources, '\0');
    const auto place = static_cast<long>(sizeof(head) + sizeof(uint64_t) * std::size_t(head.blocks));
    if (std::fseek(file, place, SEEK_SET) != 0 || std::fread(text.data(), 1, text.size(), file) != text.size())
        return false;
    names = lines::split(text);
    return true;
}

// Leave nothing behind that does not fit, not even an open file. Windows would refuse to remove it.
bool Index::open(const std::filesystem::path& path, bool writable) {
    if (read(path, writable)) return true;
    close();
    return false;
}

void Index::close() {
    file.reset();
    contents.clear();
    names.clear();
    listing = 0;
    stamp = 0;
}

std::size_t Index::extent(uint32_t count) const {
    return sizeof(Head) + sizeof(uint64_t) * std::size_t(count) + lines::join(names).size();
}

bool Index::read(const std::filesystem::path& path, bool writable) {
    close();
    file = world::open(path, writable ? "rb+" : "rb");
    Head head;
    std::vector<std::string> listed;
    if (!parse(file.get(), head, listed)) return false;
    look(listed);
    if (sum() != head.stamp) return false;
    blocks = head.blocks;
    stamp = head.stamp;
    listing = names.size();
    return true;
}

std::vector<std::string> Index::listed(const std::filesystem::path& path) {
    const auto file = world::open(path, "rb");
    Head head;
    std::vector<std::string> names;
    parse(file.get(), head, names);
    return names;
}

// Whatever was there before stays until the new file is complete.
bool Index::create(const std::filesystem::path& path, const std::vector<std::string>& sources, uint32_t count) {
    look(sources);
    file.reset();
    stamp = 0;
    blocks = count;
    const auto start = head();
    const auto text = lines::join(names);
    Bytes data(extent(count));
    std::memcpy(data.data(), &start, sizeof(start));
    std::memcpy(data.data() + data.size() - text.size(), text.data(), text.size());
    if (!replaceFile(path, data)) return false;
    file = world::open(path, "rb+");
    if (!file) return false;
    stamp = start.stamp;
    listing = names.size();
    return true;
}

// Append the new names first. The old head does not know them, so the file stays valid until the new head takes over.
bool Index::describe(const std::vector<std::string>& sources) {
    look(sources);
    if (!stamp || complete()) return stamp != 0;
    const auto known = names.begin() + static_cast<std::ptrdiff_t>(listing);
    const auto text = lines::join({known, names.end()});
    const auto next = head();
    if (!at(extent(blocks) - text.size()) || std::fwrite(text.data(), 1, text.size(), file.get()) != text.size() ||
        !at(0) || std::fwrite(&next, sizeof(next), 1, file.get()) != 1)
        return false;
    stamp = next.stamp;
    listing = names.size();
    return true;
}

uint64_t Index::label(uint32_t block) {
    uint64_t value = 0;
    Head head;
    if (!stamp || block >= blocks || !at(sizeof(head) + sizeof(value) * std::size_t(block)) ||
        std::fread(&value, sizeof(value), 1, file.get()) != 1)
        return 0;
    // Look at the stamp after the label. Whoever starts over in this file clears it first.
    if (at(0) && std::fread(&head, sizeof(head), 1, file.get()) == 1 && head.stamp == stamp) return value;
    stamp = 0;
    return 0;
}

bool Index::label(uint32_t block, uint64_t value) {
    return complete() && block < blocks && at(sizeof(Head) + sizeof(value) * std::size_t(block)) &&
           std::fwrite(&value, sizeof(value), 1, file.get()) == 1;
}
} // namespace rpc::world
