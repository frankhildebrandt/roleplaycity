#pragma once

#include <bit>
#include <cstddef>
#include <cstdint>
#include <cstring>
#include <span>
#include <string_view>

namespace rpc::world {
// A 64-bit fingerprint for our own files. It recognizes changes and damage and offers no protection against forgery.
class Digest {
  public:
    Digest& add(std::span<const std::byte> data) {
        std::size_t i = 0;
        for (; i + 8 <= data.size(); i += 8) {
            uint64_t word;
            std::memcpy(&word, data.data() + i, 8);
            mix(word);
        }
        uint64_t tail = 0;
        if (i < data.size()) std::memcpy(&tail, data.data() + i, data.size() - i);
        mix(tail);
        return add(data.size());
    }
    Digest& add(std::string_view text) { return add(std::as_bytes(std::span{text})); }
    Digest& add(uint64_t word) {
        mix(word);
        return *this;
    }

    // Zero stands for "unknown" wherever fingerprints are stored.
    uint64_t value() const {
        auto h = state;
        h = (h ^ h >> 33) * second;
        h = (h ^ h >> 29) * third;
        h ^= h >> 32;
        return h ? h : 1;
    }

  private:
    static constexpr uint64_t first = 0x9e3779b185ebca87, second = 0xc2b2ae3d27d4eb4f, third = 0x165667b19e3779f9;

    void mix(uint64_t word) {
        state ^= std::rotl(word * second, 31) * first;
        state = std::rotl(state, 27) * first + third;
    }

    uint64_t state = third;
};

inline uint64_t digest(std::span<const std::byte> data) {
    return Digest().add(data).value();
}
} // namespace rpc::world
