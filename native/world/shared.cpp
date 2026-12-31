#include "shared.hpp"
#include "digest.hpp"
#include "graphics/geometry.hpp"
#include "journal.hpp"

#include <memory>
#include <stdexcept>
#include <unordered_map>

namespace rpc::world::shared {
namespace {
// Only the baker fills these two, on its single thread.
std::unordered_map<int, uint64_t> plants;
std::unordered_map<uint64_t, Part> parts;

thread_local std::unordered_map<uint64_t, std::unique_ptr<Geometry>> models;

uint64_t keep(const Journal& journal) {
    Part part(journal, {});
    const auto digest = world::digest(part.pack());
    parts.try_emplace(digest, std::move(part));
    return digest;
}
} // namespace

// Its journal also names the plant itself.
void keep(int key, const Journal* journal) {
    if (!journal) throw std::logic_error("A shared plant needs a geometry of its own");
    auto model = *journal;
    model.plants.erase(key);
    plants[key] = keep(model);
}

// Most copies come from a model that has not changed since the last one.
uint64_t keep(Geometry& source) {
    if (!source.journal) throw std::logic_error("Geometry without notes");
    auto& journal = *source.journal;
    if (journal.kept != journal.calls.data.size()) {
        journal.digest = keep(journal);
        journal.kept = journal.calls.data.size();
        provide(journal.digest, part(journal.digest));
    }
    return journal.digest;
}

uint64_t plant(int key) {
    return plants.at(key);
}

const Part& part(uint64_t digest) {
    return parts.at(digest);
}

void provide(uint64_t digest, const Part& part) {
    auto& model = models[digest];
    if (model) return;
    auto copy = std::make_unique<Geometry>();
    replay(*copy, part.calls);
    model = std::move(copy);
}

bool provided(uint64_t digest) {
    return models.contains(digest) && models.at(digest);
}

const Geometry& model(uint64_t digest) {
    return *models.at(digest);
}
} // namespace rpc::world::shared
