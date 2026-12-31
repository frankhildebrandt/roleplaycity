#include "labels.hpp"
#include "files.hpp"
#include "lines.hpp"
#include "names.hpp"

#include <algorithm>
#include <span>
#include <system_error>
#include <utility>

namespace rpc::world {
namespace {
constexpr std::size_t largest = 1024 * 1024;

std::vector<std::string> recall(const std::filesystem::path& path) {
    const auto data = readFile(path, largest);
    return data ? lines::split({reinterpret_cast<const char*>(data->data()), data->size()}) : std::vector<std::string>();
}
} // namespace

// An own index may be out of date just because an extra has changed, so its list counts in any case.
void Labels::look(bool writable) {
    const auto index = directory / names::index;
    if (std::exchange(first, false)) {
        if (release.open(shipped) && !fits(release)) release.close();
        extras = recall(directory / names::extras);
        trusted = beyond(extras).empty();
    }
    if (own) return;
    doubt(Index::listed(index));
    if (writable) remember();
    if (own.open(index, writable) && !fits(own)) own.close();
    std::error_code error;
    if (!own && writable && release && trusted) std::filesystem::remove(index, error);
}

std::vector<std::string> Labels::beyond(const std::vector<std::string>& sources) const {
    std::vector<std::string> result;
    if (release)
        std::ranges::copy_if(sources, std::back_inserter(result), [&](const auto& name) { return !release.knows(name); });
    return result;
}

void Labels::doubt(const std::vector<std::string>& sources) {
    for (auto& name : beyond(sources)) {
        trusted = false;
        if (std::ranges::find(extras, name) != extras.end()) continue;
        extras.push_back(std::move(name));
        remembered = false;
    }
}

bool Labels::remember() {
    if (remembered) return true;
    const auto text = lines::join(extras);
    remembered = roomFor(directory, text.size(), reserve) &&
                 replaceFile(directory / names::extras, std::as_bytes(std::span(text)));
    return remembered;
}

// Without a release, an older index may be the only one that knows of a source, so its list lives on in the new one.
bool Labels::start() {
    if (!release) own.look(Index::listed(directory / names::index));
    return roomFor(directory, own.extent(blocks), reserve) && own.create(directory / names::index, {}, blocks);
}

// Remember the extras before anything else, so that no later start trusts the release again.
bool Labels::describe(const std::vector<std::string>& sources) {
    doubt(sources);
    if (!remember()) return false;
    own.look(sources);
    if (!own) return (release && trusted) || start();
    return own.complete() || (roomFor(directory, own.extent(blocks), reserve) && own.describe({}));
}

template <class Test> bool Labels::every(Test test) {
    for (uint32_t block = 0; block < blocks; ++block)
        if (!test(block)) return false;
    return true;
}

void Labels::settle() {
    if (!own || !every([&](uint32_t block) { return own.label(block) != 0; })) return;
    if (std::erase_if(extras, [&](const auto& name) { return !own.knows(name); })) remembered = false;
    trusted = beyond(extras).empty();
    if (!remember() || !release || !trusted) return;
    if (!every([&](uint32_t block) { return own.label(block) == release.label(block); })) return;
    own.close();
    std::error_code error;
    std::filesystem::remove(directory / names::index, error);
}

uint64_t Labels::of(uint32_t block) {
    const auto known = own.label(block);
    return known || !trusted ? known : release.label(block);
}

bool Labels::learn(uint32_t block, uint64_t label) {
    if (of(block) == label) return true;
    return (own || start()) && own.label(block, label);
}
} // namespace rpc::world
