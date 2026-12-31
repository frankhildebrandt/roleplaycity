#include "bundle.hpp"
#include "digest.hpp"
#include "journal.hpp"
#include "shared.hpp"

#include <utility>

namespace rpc::world {
Part::Part(const Journal& journal, std::vector<float> values)
    : numbers(std::move(values)), calls(journal.calls.data) {
    for (const int key : journal.plants) plants.push_back({key, shared::plant(key)});
    models.assign(journal.models.begin(), journal.models.end());
}

Part::Part(std::span<const std::byte> stored) {
    Reader in(stored);
    const auto count = in.take<uint16_t>();
    for (int i = 0; i < count; ++i) {
        const auto key = in.take<int>();
        plants.push_back({key, in.take<uint64_t>()});
    }
    models = in.take<std::vector<uint64_t>>();
    numbers = in.take<std::vector<float>>();
    const auto rest = in.raw(in.left());
    calls.assign(rest.begin(), rest.end());
}

Bytes Part::pack() const {
    if (calls.empty() && numbers.empty()) return {};
    Writer out;
    out.put(static_cast<uint16_t>(plants.size()));
    for (const auto& plant : plants) {
        out.put(plant.key);
        out.put(plant.digest);
    }
    out.put(models);
    out.put(numbers);
    out.raw(calls.data(), calls.size());
    return std::move(out.data);
}

uint64_t Bundle::label() const {
    Digest result;
    for (const auto& part : parts) result.add(part);
    return result.value();
}
} // namespace rpc::world
