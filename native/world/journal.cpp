#include "journal.hpp"
#include "digest.hpp"
#include "graphics/geometry.hpp"

#include <string>
#include <unordered_map>

namespace rpc::world {
namespace {
struct Entry {
    std::string name;
    Replay replay;
};

// Filled once while the Lua bindings are made, before any other thread starts to read it.
std::unordered_map<uint16_t, Entry>& known() {
    static std::unordered_map<uint16_t, Entry> entries;
    return entries;
}
} // namespace

uint16_t enter(std::string_view name, std::string_view arguments, Replay replay) {
    const auto full = std::string(name) + "/" + std::string(arguments);
    const auto number = static_cast<uint16_t>(Digest().add(full).value());
    const auto [entry, added] = known().try_emplace(number, Entry{full, replay});
    if (!added && entry->second.name != full) throw std::logic_error("Two geometry calls share a number: " + full);
    return number;
}

void replay(Geometry& geometry, std::span<const std::byte> calls) {
    Reader in(calls);
    while (!in.empty()) {
        const auto entry = known().find(in.take<uint16_t>());
        if (entry == known().end()) throw std::runtime_error("Unknown geometry call");
        entry->second.replay(geometry, in);
    }
}

namespace {
std::unordered_map<int, Bytes>& plants() {
    static std::unordered_map<int, Bytes> journals;
    return journals;
}
} // namespace

void keepPlant(int key, const Journal* journal) {
    if (!journal) throw std::logic_error("A shared plant needs a geometry of its own");
    plants()[key] = journal->calls.data;
}

const Bytes& plantCalls(int key) {
    return plants().at(key);
}

Journal* journalOf(Geometry& geometry) {
    return geometry.journal.get();
}
} // namespace rpc::world
