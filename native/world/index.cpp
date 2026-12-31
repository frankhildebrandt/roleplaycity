#include "index.hpp"
#include "digest.hpp"
#include "lines.hpp"

namespace rpc::world {
namespace {
constexpr uint64_t magic = 0x3158444943505200; // "\0RPCIDX1"
constexpr std::size_t largest = 16 * 1024 * 1024;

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
    for (const auto& name : sources)
        if (!contents.contains(name)) contents.emplace(name, digestOf(name));
}

// Also covers the native code that builds shapes, see cmake/world_cache.cmake.
uint64_t Index::sum() const {
    auto result = Digest().add(std::string(RPC_SHAPES));
    for (const auto& [name, content] : contents) result.add(name).add(content);
    return result.value();
}

std::vector<std::string> Index::sources() const {
    std::vector<std::string> result;
    for (const auto& [name, content] : contents) result.push_back(name);
    return result;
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
    stamp = 0;
}

std::size_t Index::extent(uint32_t count) const {
    return sizeof(Head) + sizeof(uint64_t) * std::size_t(count) + lines::join(sources()).size();
}

bool Index::read(const std::filesystem::path& path, bool writable) {
    stamp = 0;
    file = world::open(path, writable ? "rb+" : "rb");
    Head head;
    std::vector<std::string> names;
    if (!parse(file.get(), head, names) || !head.stamp) return false;
    contents.clear();
    look(names);
    if (sum() != head.stamp) return false;
    blocks = head.blocks;
    stamp = head.stamp;
    return true;
}

std::vector<std::string> Index::listed(const std::filesystem::path& path) {
    const auto file = world::open(path, "rb");
    Head head;
    std::vector<std::string> names;
    parse(file.get(), head, names);
    return names;
}

// The stamp goes last. Until then nobody trusts the labels.
bool Index::create(const std::filesystem::path& path, const std::vector<std::string>& sources, uint32_t count) {
    stamp = 0;
    file = world::open(path, "wb+");
    if (!file) return false;
    const Head head{magic, 0, count, 0};
    const std::vector<uint64_t> unknown(count);
    if (std::fwrite(&head, sizeof(head), 1, file.get()) != 1 ||
        std::fwrite(unknown.data(), sizeof(uint64_t), count, file.get()) != count)
        return false;
    blocks = count;
    return describe(sources);
}

bool Index::describe(const std::vector<std::string>& sources) {
    look(sources);
    const auto text = lines::join(this->sources());
    Head head{magic, 0, blocks, static_cast<uint32_t>(text.size())};
    const auto put = [&] { return at(0) && std::fwrite(&head, sizeof(head), 1, file.get()) == 1; };
    if (!put() || !at(sizeof(head) + sizeof(uint64_t) * std::size_t(blocks)) ||
        std::fwrite(text.data(), 1, text.size(), file.get()) != text.size())
        return false;
    head.stamp = sum();
    if (!put()) return false;
    stamp = head.stamp;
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
    return stamp && block < blocks && at(sizeof(Head) + sizeof(value) * std::size_t(block)) &&
           std::fwrite(&value, sizeof(value), 1, file.get()) == 1;
}
} // namespace rpc::world
