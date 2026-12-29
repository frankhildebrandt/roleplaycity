#pragma once

#include "modules.hpp"
#include "beams.hpp"
#include "color.hpp"
#include "film_settings.hpp"
#include "grade.hpp"
#include "objects.hpp"
#include "plumes.hpp"
#include "object_groups.hpp"
#include "quarters.hpp"
#include "skin_batch.hpp"
#include "terrain_batch.hpp"
#include "trance.hpp"

#include <sol/sol.hpp>

#include <algorithm>
#include <memory>
#include <stdexcept>
#include <vector>

namespace rpc {
inline FilmSettings readFilm(const sol::table& values) {
    const auto on = [&](const char* name) { return values.get_or(name, false); };
    return {on("hdr"), on("bloom"), on("grading"), on("shafts"), on("emission"), on("polish"),
            on("occlusion"), on("clouds"), on("scatter"), on("bounce"), on("mirrors"),
            on("skyline"), on("steam"), on("iris"), on("billows"),
            on("fineBloom"), on("fineShafts")};
}

inline Vector3 readTone(const sol::table& values) {
    return {values.get<float>(1), values.get<float>(2), values.get<float>(3)};
}

// A threshold of zero has its own meaning for the bloom, so keep a little distance.
inline Look readLook(const sol::table& values) {
    const Glow usual;
    return {{readTone(values["shadows"]), values["saturation"], readTone(values["lights"]), values["contrast"],
             values["exposure"]},
            {std::max(values["glow"].get_or(usual.strength), 0.0f),
             std::max(values["threshold"].get_or(usual.threshold), 0.1f)}};
}

inline Trance readTrance(const sol::table& values) {
    const auto at = [&](const char* name) { return values.get<float>(name); };
    return {{at("roll"), at("double"), at("ripple"), at("phase")},
            {at("fringe"), at("rim"), at("mist"), at("saturation")},
            {at("red"), at("green"), at("blue"), at("zoom")}};
}

// Read a flat list with a colour in the fourth place of every row. The rows end up in the order of the list.
template <std::size_t stride, class Row, class Make> std::vector<Row> readRows(const sol::table& values, Make make) {
    const auto count = values.size();
    if (count % stride) throw std::invalid_argument("Incomplete list for the renderer");
    std::vector<Row> rows;
    rows.reserve(count / stride);
    for (std::size_t i = 1; i <= count; i += stride)
        rows.push_back(make([&](std::size_t k) { return values.raw_get<float>(i + k); }, values.raw_get<uint32_t>(i + 3)));
    return rows;
}

template <class Renderer> void registerRenderer(sol::state& lua) {
    lua.new_usertype<StaticModel>("StaticModel", sol::constructors<StaticModel(const std::string&)>(),
                                  "release", &StaticModel::release, "prepare", &StaticModel::prepare,
                                  "matches", &StaticModel::matches);
    lua.new_usertype<ObjectGroups>("ObjectGroups", sol::constructors<ObjectGroups()>(),
                                     "select", &ObjectGroups::select, "add", &ObjectGroups::add,
                                     "history", &ObjectGroups::history,
                                     "previous", &ObjectGroups::previous, "shape", &ObjectGroups::shape,
                                     "bind", &ObjectGroups::bind, "collect", &ObjectGroups::collect);
    lua.new_usertype<TerrainBatch>("TerrainBatch", sol::constructors<TerrainBatch()>(),
                                    "add", &TerrainBatch::add, "draw", &TerrainBatch::draw<Renderer>,
                                    "tile", &TerrainBatch::tile, "fade", &TerrainBatch::fade,
                                    "drawTiles", &TerrainBatch::drawTiles<Renderer>);
    lua.new_usertype<SkinBatch>("SkinBatch", sol::constructors<SkinBatch()>(),
                                "add", &SkinBatch::add, "drape", &SkinBatch::drape,
                                "show", &SkinBatch::show, "draw", &SkinBatch::draw<Renderer>);
    auto renderer =
        lua.new_usertype<Renderer>("Renderer", sol::factories([](int size, sol::function source) {
                                       return std::make_unique<Renderer>(size, [&](const char* name) {
                                           return source(name).get<std::string>();
                                       });
                                   }));
    renderer.set_function("beginShadow", &Renderer::beginShadow);
    renderer.set_function("beginLayer", &Renderer::beginLayer);
    renderer.set_function("endShadow", &Renderer::endShadow);
    renderer.set_function("beginCover", &Renderer::beginCover);
    renderer.set_function("endCover", &Renderer::endCover);
    renderer.set_function("bakeSky", &Renderer::bakeSky);
    renderer.set_function("effects", &Renderer::effects);
    renderer.set_function("film", [](Renderer& renderer, sol::table values) { renderer.film(readFilm(values)); });
    renderer.set_function("antialias", &Renderer::antialias);
    renderer.set_function("resolution", &Renderer::resolution);
    renderer.set_function("grade", [](Renderer& renderer, sol::table values) { renderer.grade(readLook(values)); });
    renderer.set_function("trance", [](Renderer& renderer, sol::table values) { renderer.trance(readTrance(values)); });
    renderer.set_function("sight", &Renderer::sight);
    renderer.set_function("beginEffects", &Renderer::beginEffects);
    renderer.set_function("endEffects", &Renderer::endEffects);
    renderer.set_function("begin", &Renderer::begin);
    renderer.set_function("studio", &Renderer::studio);
    renderer.set_function("visible", &Renderer::visible);
    renderer.set_function("pose", &Renderer::pose);
    renderer.set_function("part", [](Renderer& renderer, const SkinMesh& mesh, const Surface& texture, int kind,
                                     uint32_t tint, uint32_t accent, float variant, bool translucent) {
        renderer.part(mesh, texture, kind, tint, skinDetail(accent, variant), translucent);
    });
    renderer.set_function("light", &Renderer::light);
    renderer.set_function("saveFixtures", &Renderer::saveFixtures);
    renderer.set_function("useFixtures", &Renderer::useFixtures);
    renderer.set_function("movingLight", &Renderer::movingLight);
    renderer.set_function("beam", [](Renderer& renderer, float x, float y, float z, float dx, float dy, float dz,
                                     float range, float edge, uint32_t rgb, float power, float haze) {
        renderer.beam({{x, y, z}, range, Vector3Normalize({dx, dy, dz}), edge, adapted(linear(color(rgb))) * power, haze});
    });
    // Five numbers per lamp: place, colour and power.
    renderer.set_function("skyline", [](Renderer& renderer, sol::table values) {
        renderer.skyline(readRows<5, DistantLamp>(values, [](auto at, uint32_t rgb) {
            return DistantLamp{{at(0), at(1), at(2)}, adapted(linear(color(rgb))) * at(4)};
        }));
    });
    // Six numbers per source: place, colour, power and width of the opening.
    renderer.set_function("steam", [](Renderer& renderer, sol::table values) {
        renderer.steam(readRows<6, Plume>(values, [](auto at, uint32_t rgb) {
            return Plume{{at(0), at(1), at(2)}, at(5), linear(color(rgb)), at(4)};
        }));
    });
    renderer.set_function("illuminate", &Renderer::illuminate);
    renderer.set_function("shadowSize", &Renderer::shadowSize);
    renderer.set_function("lampShadows", &Renderer::lampShadows);
    renderer.set_function("grain", &Renderer::grain);
    renderer.set_function("beginLamp", &Renderer::beginLamp);
    renderer.set_function("endLamp", &Renderer::endLamp);
    renderer.set_function("halos", &Renderer::halos);
    renderer.set_function("contact", &Renderer::contact);
    renderer.set_function("atmosphere", &Renderer::atmosphere);
    renderer.set_function("beginReflection", [](Renderer& renderer, float height, sol::optional<int> width) {
        return renderer.beginReflection(height, std::clamp(width.value_or(640), 640, 1920));
    });
    renderer.set_function("endReflection", &Renderer::endReflection);
    renderer.set_function("particles", &Renderer::particles);
    renderer.set_function("draw", &Renderer::draw);
    renderer.set_function("attach", &Renderer::attach);
    renderer.set_function("objects", &Renderer::objects);
    renderer.set_function("group", [](Renderer& renderer, ObjectGroups& groups) { return groups.draw(renderer); });
    renderer.set_function("submit", &Renderer::submit);
    renderer.set_function("finish", &Renderer::finish);
    renderer.set_function("project", &Renderer::project);
}
} // namespace rpc
