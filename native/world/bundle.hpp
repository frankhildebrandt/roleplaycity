#pragma once

#include "part.hpp"

#include <cstdint>
#include <set>
#include <vector>

namespace rpc::world {
// The parts of one block in the making.
struct Bundle {
    std::vector<Bytes> parts;
    std::set<uint64_t> shared; // the models that its parts need

    void add(const Journal& journal, std::vector<float> numbers) {
        const Part part(journal, std::move(numbers));
        for (const auto& plant : part.plants) shared.insert(plant.digest);
        shared.insert(part.models.begin(), part.models.end());
        parts.push_back(part.pack());
    }
    // Follows from the content alone, including the shapes of the shared plants.
    uint64_t label() const;
};
} // namespace rpc::world
