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

void Labels::look(bool writable) {
    std::error_code error;
    const auto index = directory / names::index;
    if (std::exchange(first, false)) {
        if (release.open(shipped) && !fits(release)) release.close();
        extras = recall(directory / names::extras);
        trusted = beyond(extras).empty();
        if (writable && release && trusted) std::filesystem::remove(directory / names::extras, error);
    }
    if (own) return;
    if (own.open(index, writable) && !fits(own)) own.close();
    if (own && !beyond(own.sources()).empty()) {
        trusted = false;
        if (writable) distrust(own.sources());
    }
    if (!own && writable && release && trusted) std::filesystem::remove(index, error);
}

std::vector<std::string> Labels::beyond(const std::vector<std::string>& sources) const {
    std::vector<std::string> result;
    if (release)
        std::ranges::copy_if(sources, std::back_inserter(result), [&](const auto& name) { return !release.knows(name); });
    return result;
}

// Remember the extras before anything else, so that no later start trusts the release again.
bool Labels::distrust(const std::vector<std::string>& sources) {
    auto unlisted = beyond(sources);
    std::erase_if(unlisted, [&](const auto& name) { return std::ranges::find(extras, name) != extras.end(); });
    if (unlisted.empty()) return true;
    trusted = false;
    extras.insert(extras.end(), unlisted.begin(), unlisted.end());
    const auto text = lines::join(extras);
    return roomFor(directory, text.size(), reserve) &&
           replaceFile(directory / names::extras, std::as_bytes(std::span(text)));
}

bool Labels::start() {
    own.look(extras);
    return roomFor(directory, own.extent(blocks), reserve) && own.create(directory / names::index, {}, blocks);
}

bool Labels::describe(const std::vector<std::string>& sources) {
    if (!distrust(sources)) return false;
    const bool complete = std::ranges::all_of(sources, [&](const auto& name) { return own.knows(name); });
    if (own && complete) return true;
    own.look(sources);
    if (!own) return (release && trusted) || start();
    return roomFor(directory, own.extent(blocks), reserve) && own.describe({});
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
