#pragma once

#include "bytes.hpp"

#include <array>
#include <set>
#include <string>
#include <string_view>
#include <tuple>
#include <type_traits>

namespace rpc {
class Geometry;
}

namespace rpc::world {
// Everything Lua has asked of one geometry. Repeating it yields the same vertices without Lua.
struct Journal {
    Writer calls;
    std::set<int> plants;      // keys of the shared plants it refers to
    std::set<uint64_t> models; // the shared models it copies from

    // Its own digest as a shared model, and how many bytes of calls that covers.
    uint64_t digest = 0;
    std::size_t kept = 0;
};

using Replay = void (*)(Geometry&, Reader&);

// The number of a call follows from its name and arguments, so new calls leave old journals readable.
uint16_t enter(std::string_view name, std::string_view arguments, Replay replay);
// Repeat a journal on empty geometry. Throws on damaged data and on calls this program does not know.
void replay(Geometry& geometry, std::span<const std::byte> calls);

// One letter for each kind of argument.
template <class T> struct Letter {
    static std::string text() {
        if constexpr (std::is_same_v<T, bool>) return "b";
        else if constexpr (std::is_integral_v<T>) return sizeof(T) == 8 ? "z" : std::is_signed_v<T> ? "i" : "u";
        else return sizeof(T) == 8 ? "d" : "f";
    }
};
template <class T> struct Letter<sol::optional<T>> {
    static std::string text() { return Letter<T>::text() + "?"; }
};
template <class T, std::size_t n> struct Letter<std::array<T, n>> {
    static std::string text() { return "a" + std::to_string(n * sizeof(T)); }
};
template <class T> struct Letter<std::vector<T>> {
    static std::string text() { return "v" + std::to_string(sizeof(T)); }
};

// The size of a word differs between platforms, its place in a file must not.
template <class T>
using Stored = std::conditional_t<std::is_same_v<T, std::size_t>, uint64_t, T>;

Journal* journalOf(Geometry& geometry);

template <class F, class Call> struct Noted;
template <class F, class R, class... A> struct Noted<F, R (F::*)(Geometry&, A...) const> {
    // Part of the type, so the wrapped function needs no state of its own.
    static inline uint16_t number = 0;

    static auto wrap(std::string_view name) {
        std::string arguments;
        ((arguments += Letter<Stored<std::decay_t<A>>>::text()), ...);
        number = enter(name, arguments, [](Geometry& g, Reader& in) {
            // Braces keep the order in which the arguments were written.
            std::tuple<Stored<std::decay_t<A>>...> values{in.take<Stored<std::decay_t<A>>>()...};
            std::apply([&](const auto&... value) { F{}(g, static_cast<std::decay_t<A>>(value)...); }, values);
        });
        return [](Geometry& g, A... values) -> R {
            if (auto* journal = journalOf(g)) {
                journal->calls.put(number);
                (journal->calls.put(static_cast<Stored<std::decay_t<A>>>(values)), ...);
            }
            return F{}(g, values...);
        };
    }
};

// Wrap a stateless function on geometry so it takes notes while the world is being baked.
template <class F> auto noted(std::string_view name, F) {
    return Noted<F, decltype(&F::operator())>::wrap(name);
}

// A method as such a function.
template <class M> struct Method;
template <class R, class... A> struct Method<R (Geometry::*)(A...)> {
    template <auto method> static constexpr auto call = [](Geometry& g, A... values) -> R {
        return (g.*method)(values...);
    };
};
template <auto M> inline constexpr auto method = Method<decltype(M)>::template call<M>;
} // namespace rpc::world
