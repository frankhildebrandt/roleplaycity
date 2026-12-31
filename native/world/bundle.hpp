#pragma once

#include "part.hpp"

#include <cstdint>
#include <vector>

namespace rpc::world {
// The parts of one block in the making.
struct Bundle {
    std::vector<Bytes> parts;
    std::vector<Part::Plant> plants;

    void add(const Journal& journal, std::vector<float> numbers) {
        const Part part(journal, std::move(numbers));
        plants.insert(plants.end(), part.plants.begin(), part.plants.end());
        parts.push_back(part.pack());
    }
    // Follows from the content alone, including the shapes of the shared plants.
    uint64_t label() const;
};
} // namespace rpc::world
