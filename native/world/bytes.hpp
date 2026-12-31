#pragma once

#include <sol/sol.hpp>

#include <cstddef>
#include <cstdint>
#include <cstring>
#include <span>
#include <stdexcept>
#include <type_traits>
#include <vector>

namespace rpc::world {
using Bytes = std::vector<std::byte>;

template <class T> struct Packing;

// Append plain values without the padding a struct around them would need.
class Writer {
  public:
    template <class T> void put(const T& value) { Packing<T>::put(*this, value); }
    void raw(const void* source, std::size_t size) {
        const auto* first = static_cast<const std::byte*>(source);
        data.insert(data.end(), first, first + size);
    }
    Bytes data;
};

// Read the same values back. Damaged files must never lead past the end or to a huge allocation.
class Reader {
  public:
    explicit Reader(std::span<const std::byte> data) : rest(data) {}

    template <class T> T take() { return Packing<T>::take(*this); }
    std::span<const std::byte> raw(std::size_t size) {
        if (size > rest.size()) throw std::runtime_error("Truncated world data");
        const auto result = rest.first(size);
        rest = rest.subspan(size);
        return result;
    }
    bool empty() const { return rest.empty(); }
    std::size_t left() const { return rest.size(); }

  private:
    std::span<const std::byte> rest;
};

template <class T> struct Packing {
    static_assert(std::is_trivially_copyable_v<T> && !std::is_pointer_v<T>);
    static void put(Writer& out, const T& value) { out.raw(&value, sizeof(T)); }
    static T take(Reader& in) {
        T value;
        std::memcpy(&value, in.raw(sizeof(T)).data(), sizeof(T));
        return value;
    }
};

template <class T> struct Packing<sol::optional<T>> {
    static void put(Writer& out, const sol::optional<T>& value) {
        out.put(static_cast<uint8_t>(value.has_value()));
        if (value) out.put(*value);
    }
    static sol::optional<T> take(Reader& in) {
        if (!in.take<uint8_t>()) return sol::nullopt;
        return in.take<T>();
    }
};

template <class T> struct Packing<std::vector<T>> {
    static void put(Writer& out, const std::vector<T>& values) {
        out.put(static_cast<uint32_t>(values.size()));
        out.raw(values.data(), values.size() * sizeof(T));
    }
    static std::vector<T> take(Reader& in) {
        const std::size_t count = in.take<uint32_t>();
        const auto source = in.raw(count * sizeof(T));
        std::vector<T> values(count);
        if (count) std::memcpy(values.data(), source.data(), source.size());
        return values;
    }
};
} // namespace rpc::world
