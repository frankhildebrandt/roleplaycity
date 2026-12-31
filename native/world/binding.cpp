#include "modules.hpp"

#include "bakery.hpp"
#include "focus.hpp"
#include "graphics/geometry.hpp"
#include "journal.hpp"
#include "loader.hpp"

#include <sol/sol.hpp>

#include <memory>
#include <tuple>
#include <utility>

namespace rpc {
namespace {
using namespace world;
using Strings = sol::as_table_t<std::vector<std::string>>;

std::filesystem::path place(const std::string& text) {
    return std::u8string(text.begin(), text.end());
}

std::vector<float> numbers(const sol::object& given) {
    std::vector<float> values;
    if (!given.is<sol::table>()) return values;
    const auto source = given.as<sol::table>();
    values.reserve(source.size());
    for (std::size_t i = 1; i <= source.size(); ++i) values.push_back(source.raw_get<float>(i));
    return values;
}

const char* stateOf(const Job& job) {
    switch (job.state()) {
    case Job::waiting: return "waiting";
    case Job::ready: return "ready";
    default: return "absent";
    }
}

// Hand the finished mesh to Lua once. It still has to be uploaded.
std::unique_ptr<Geometry> collect(Job& job) {
    if (job.state() != Job::ready || !job.mesh) throw std::logic_error("Baked mesh is not ready");
    return std::move(job.mesh);
}

void bindReading(sol::state& lua, sol::table& cache) {
    lua.new_usertype<Job>("BakedMesh", sol::no_constructor, "state", &stateOf, "mesh", &collect, "drop", &Job::drop,
                          "numbers", [](Job& job) { return sol::as_table(std::move(job.numbers)); });
    lua.new_usertype<Loader>("BakedWorld", sol::no_constructor, "request", &Loader::request);
    cache.set_function("open", [](const std::string& directory, const std::string& shipped) {
        return std::make_unique<Loader>(place(directory), place(shipped));
    });
}

void bindBaking(sol::state& lua, sol::table& cache) {
    cache.new_enum("outcome", "kept", Bakery::Outcome::kept, "written", Bakery::Outcome::written, "refused",
                   Bakery::Outcome::refused, "failed", Bakery::Outcome::failed);
    auto bundle = lua.new_usertype<Bundle>("WorldBundle", sol::constructors<Bundle()>());
    // The collector of Lua does not know how large these objects are, so empty them right after their use.
    bundle.set_function("add", [](Bundle& bundle, Geometry& mesh, const sol::object& values) {
        if (!mesh.journal) throw std::logic_error("Geometry without notes");
        bundle.add(std::exchange(*mesh.journal, {}), numbers(values));
    });
    bundle.set_function("numbers", [](Bundle& bundle, const sol::object& values) {
        bundle.add(Journal{}, numbers(values));
    });
    bundle.set_function("skip", [](Bundle& bundle) { bundle.parts.emplace_back(); });

    auto bakery = lua.new_usertype<Bakery>("Bakery", sol::no_constructor);
    bakery.set_function("fresh", &Bakery::fresh);
    bakery.set_function("knows", &Bakery::knows);
    bakery.set_function("settle", &Bakery::settle);
    bakery.set_function("finish", [](Bakery& bakery, const std::string& name, uint32_t block, Bundle& bundle) {
        return bakery.finish(name, block, std::exchange(bundle, {}));
    });
    bakery.set_function("informed", &Bakery::informed);
    bakery.set_function("describe", [](Bakery& b, Strings sources) { return b.describe(sources.value()); });
    cache.set_function("bakery", [](const std::string& directory, const std::string& shipped, uint32_t blocks,
                                    double budget, sol::optional<double> reserve) {
        auto result = std::make_unique<Bakery>(place(directory), place(shipped), blocks,
                                               static_cast<std::uintmax_t>(budget),
                                               reserve ? static_cast<std::uintmax_t>(*reserve) : defaultReserve);
        return *result ? std::move(result) : nullptr;
    });

    auto index = lua.new_usertype<Index>("WorldIndex", sol::constructors<Index()>());
    index.set_function("open", [](Index& index, const std::string& path) { return index.open(place(path)); });
    index.set_function("create", [](Index& index, const std::string& path, Strings sources, uint32_t blocks) {
        return index.create(place(path), sources.value(), blocks);
    });
    index.set_function("describe", [](Index& index, Strings sources) { return index.describe(sources.value()); });
    index.set_function("sources", [](const Index& index) { return sol::as_table(index.sources()); });
    index.set_function("size", &Index::size);
    index.set_function("close", &Index::close);
    index.set_function("note", [](Index& index, uint32_t block, const Bundle& bundle) {
        return index.label(block, bundle.label());
    });
    // Take over what another index knows about a block.
    index.set_function("adopt", [](Index& index, uint32_t block, Index& other) {
        const auto label = other.label(block);
        return label && index.label(block, label);
    });
    index.set_function("same", [](Index& index, uint32_t block, Index& other) {
        return index.label(block) == other.label(block);
    });

    cache.set_function("note", [](bool active) { Geometry::noting = active; });
    cache.set_function("yield", &yieldToGame);
    cache.set_function("abandoned", [] { return Focus::input().over(); });
    cache.set_function("focus", [](sol::this_state state) {
        const auto place = Focus::input().place();
        if (!place) return std::tuple(sol::object(sol::lua_nil), sol::object(sol::lua_nil));
        return std::tuple(sol::make_object(state, place->first), sol::make_object(state, place->second));
    });
}
} // namespace

void bindWorldCache(sol::state& lua) {
    auto cache = lua.create_named_table("WorldCache");
    bindReading(lua, cache);
    bindBaking(lua, cache);
}
} // namespace rpc
