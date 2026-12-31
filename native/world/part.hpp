#pragma once

#include "bytes.hpp"

#include <memory>
#include <vector>

namespace rpc {
class Geometry;
}

namespace rpc::world {
struct Journal;

// One mesh of the world as it lies on disk: the shared models it needs, loose numbers that belong to it and its calls.
struct Part {
    struct Plant {
        int key;
        uint64_t digest;
    };
    std::vector<Plant> plants;
    std::vector<uint64_t> models;
    std::vector<float> numbers;
    Bytes calls;

    Part() = default;
    Part(const Journal& journal, std::vector<float> numbers);
    explicit Part(std::span<const std::byte> stored);
    Bytes pack() const;
};
} // namespace rpc::world
