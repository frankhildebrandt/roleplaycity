#pragma once

#include "modules.hpp"
#include "beams.hpp"
#include "color.hpp"
#include "film_settings.hpp"
#include "frame.hpp"
#include "grade.hpp"
#include "hot_air.hpp"
#include "lamp_grid.hpp"
#include "proof.hpp"
#include "looking_glass.hpp"
#include "spots.hpp"
#include "objects.hpp"
#include "marks.hpp"
#include "puffs.hpp"
#include "stamps.hpp"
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
#include <utility>
#include <vector>

namespace rpc {
using LoadingFrame = sol::optional<sol::protected_function>;

inline FilmSettings readFilm(const sol::table& values) {
    const auto on = [&](const char* name) { return values.get_or(name, false); };
    return {on("hdr"), on("bloom"), on("grading"), on("shafts"), on("emission"), on("polish"),
            on("occlusion"), on("clouds"), on("scatter"), on("bounce"), on("mirrors"),
            on("skyline"), on("steam"), on("iris"), on("billows"),
            on("sunrays"), on("relief"), on("tracks"), on("chipped"), on("penumbra"), on("windows"),
            on("daylight"), on("raindrops"), on("folds"), on("highlights"), on("fineBloom")};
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

inline Plate readPlate(const sol::table& values) {
    return {values.get_or("raster", 0), values.get_or("share", 1.0f)};
}

inline Proof readProof(const sol::table& values) {
    const auto at = [&](const char* name, float usual) { return values.get_or(name, usual); };
    return {{at("red", 1), at("green", 1), at("blue", 1)}, at("vignette", 0), {at("width", 1), at("height", 1)},
            {at("x", 0), at("y", 0)}, at("grain", 0), at("peaking", 0)};
}

// The part of an imported model that hangs loose, from a pole or below an edge.
inline Cloth readCloth(const sol::table& values) {
    Cloth cloth{.low = values.get_or("low", -INFINITY), .back = values.get_or("back", -INFINITY)};
    for (const auto& [name, kind] : {std::pair{"flag", Cloth::flag}, {"hem", Cloth::hem}, {"sheet", Cloth::sheet}}) {
        const auto edge = values.get<sol::optional<float>>(name);
        if (!edge) continue;
        cloth.kind = kind;
        cloth.edge = *edge;
    }
    if (cloth.kind == Cloth::none) throw std::invalid_argument("Cloth needs an edge");
    return cloth;
}

// Visit the rows of a flat list. The callback gets a function that reads one number of its row.
template <std::size_t stride, class Visit> void eachRow(const sol::table& values, Visit visit) {
    const auto count = values.size();
    if (count % stride) throw std::invalid_argument("Incomplete list for the renderer");
    for (std::size_t i = 1; i <= count; i += stride) visit([&](std::size_t k) { return values.raw_get<float>(i + k); }, i);
}

// Read a flat list with a colour in the fourth place of every row. The rows end up in the order of the list.
template <std::size_t stride, class Row, class Make> std::vector<Row> readRows(const sol::table& values, Make make) {
    std::vector<Row> rows;
    rows.reserve(values.size() / stride);
    eachRow<stride>(values, [&](const auto& at, std::size_t i) { rows.push_back(make(at, values.raw_get<uint32_t>(i + 3))); });
    return rows;
}

template <class Renderer> void registerRenderer(sol::state& lua) {
    const auto model = [](const std::string& path, sol::optional<sol::table> cloth) {
        return std::make_unique<StaticModel>(path, cloth ? readCloth(*cloth) : Cloth{});
    };
    lua.new_usertype<StaticModel>("StaticModel", "new", sol::factories(model),
                                  "release", &StaticModel::release, "prepare", &StaticModel::prepare,
                                  "matches", &StaticModel::matches);
    lua.new_usertype<ObjectGroups>("ObjectGroups", sol::constructors<ObjectGroups()>(),
                                     "select", &ObjectGroups::select, "add", &ObjectGroups::add,
                                     "history", &ObjectGroups::history,
                                     "previous", &ObjectGroups::previous, "shape", &ObjectGroups::shape,
                                     "bind", &ObjectGroups::bind, "tally", &ObjectGroups::tally, "collect", &ObjectGroups::collect);
    lua.new_usertype<TerrainBatch>("TerrainBatch", sol::constructors<TerrainBatch()>(),
                                    "add", &TerrainBatch::add, "draw", &TerrainBatch::draw<Renderer>,
                                    "tile", &TerrainBatch::tile, "fade", &TerrainBatch::fade,
                                    "drawTiles", &TerrainBatch::drawTiles<Renderer>);
    lua.new_usertype<SkinBatch>("SkinBatch", sol::constructors<SkinBatch()>(),
                                "add", &SkinBatch::add, "zone", &SkinBatch::zone, "drape", &SkinBatch::drape, "fasten", &SkinBatch::fasten,
                                "fold", &SkinBatch::fold,
                                "show", &SkinBatch::show, "draw", &SkinBatch::draw<Renderer>);
    auto create = [](int size, sol::function source, LoadingFrame draw) {
        const auto shader = [&](const char* name) { return source(name).get<std::string>(); };
        return std::make_unique<Renderer>(size, shader, draw);
    };
    auto renderer = lua.new_usertype<Renderer>("Renderer", sol::factories(create));
    renderer.set_function("beginShadow", &Renderer::beginShadow);
    renderer.set_function("beginLayer", &Renderer::beginLayer);
    renderer.set_function("endShadow", &Renderer::endShadow);
    renderer.set_function("beginCover", &Renderer::beginCover);
    renderer.set_function("endCover", &Renderer::endCover);
    renderer.set_function("bakeSky", &Renderer::bakeSky);
    renderer.set_function("workload", &Renderer::workload);
    renderer.set_function("effects", &Renderer::effects);
    renderer.set_function("film", [](Renderer& renderer, sol::table values, LoadingFrame draw) {
        renderer.film(readFilm(values), draw);
    });
    renderer.set_function("antialias", &Renderer::antialias);
    renderer.set_function("resolution", &Renderer::resolution);
    renderer.set_function("grade", [](Renderer& renderer, sol::table values) { renderer.grade(readLook(values)); });
    renderer.set_function("trance", [](Renderer& renderer, sol::table values) { renderer.trance(readTrance(values)); });
    renderer.set_function("aperture", &Renderer::aperture);
    renderer.set_function("aimRange", &Renderer::aimRange);
    renderer.set_function("range", [](Renderer& renderer) {
        const auto metres = renderer.range();
        return metres ? sol::optional<float>(*metres) : sol::nullopt;
    });
    // The raster and its share, then the development, see proof.hpp.
    renderer.set_function("develop", [](Renderer& renderer, const sol::table& values) {
        renderer.develop(readPlate(values), readProof(values));
    });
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
    // The underside and top of a closed floor, its outline and its openings: left, back, right and front of each.
    renderer.set_function("slab", [](Renderer& renderer, float bottom, float top, float left, float back, float right,
                                     float front, sol::table openings) {
        Slab slab{bottom, top, {left, back, right, front}, {}};
        eachRow<4>(openings, [&](const auto& at, std::size_t) { slab.openings.push_back({at(0), at(1), at(2), at(3)}); });
        renderer.slab(std::move(slab));
    });
    renderer.set_function("saveFixtures", &Renderer::saveFixtures);
    renderer.set_function("useFixtures", &Renderer::useFixtures);
    renderer.set_function("movingLight", &Renderer::movingLight);
    renderer.set_function("beam", [](Renderer& renderer, float x, float y, float z, float dx, float dy, float dz,
                                     float range, float edge, uint32_t rgb, float power, float haze) {
        renderer.beam({{x, y, z}, range, Vector3Normalize({dx, dy, dz}), edge, adapted(linear(color(rgb))) * power, haze});
    });
    // The direction, the range and half the width at a distance of one. The table may add a line above which the light
    // ends, half the distance between two headlights, the way to the first wall and whether it is a faint one.
    renderer.set_function("spotLight", [](Renderer& renderer, float x, float y, float z, float dx, float dy, float dz,
                                          float range, float slope, uint32_t rgb, float power,
                                          sol::optional<sol::table> shape) {
        rpc::Cone cone{Vector3Normalize({dx, dy, dz}), slope};
        if (shape) {
            cone.lift = shape->get_or("lift", cone.lift);
            cone.twin = shape->get_or("twin", cone.twin);
            cone.stop = shape->get_or("stop", cone.stop);
            cone.faint = shape->get_or("faint", cone.faint);
        }
        renderer.spotLight({x, y, z}, range, cone, rgb, power);
    });
    renderer.set_function("beginSpot", &Renderer::beginSpot);
    renderer.set_function("endSpot", &Renderer::endSpot);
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
    renderer.set_function("portraits", [](Renderer& renderer, sol::table values) {
        std::vector<const Geometry*> plants;
        for (std::size_t i = 1; i <= values.size(); ++i) plants.push_back(&values.get<Geometry&>(i));
        renderer.portraits(plants);
    });
    renderer.set_function("mark", [](Renderer& renderer, const sol::table& values) {
        const auto number = [&](const char* name) { return values.get_or(name, 0.0f); };
        renderer.mark({{number("x"), number("y"), number("z")}, number("yaw"), number("length"), number("width"),
                       number("shape"), number("matter"), number("rise"), number("strength"), number("life"), 0,
                       number("above"), number("exposure"), number("open"), number("falloff")});
    });
    renderer.set_function("puff", [](Renderer& renderer, const sol::table& values) {
        const auto number = [&](const char* name) { return values.get_or(name, 0.0f); };
        const auto light = [&](const char* name) { return linear(color(values.get_or(name, uint32_t{0}))); };
        renderer.puff({{number("x"), number("y"), number("z")}, 0, {number("dx"), number("dy"), number("dz")},
                       number("life"), light("color"), number("cover"), light("glow") * number("shine"), number("grit"),
                       number("size"), number("growth"), number("rise"), number("puddle")});
    });
    // Seven numbers per stamp on the plants: both ends of its way, radius, strength and life, see stamps.hpp.
    renderer.set_function("tread", [](Renderer& renderer, const sol::table& numbers) {
        eachRow<7>(numbers, [&](const auto& at, std::size_t) { renderer.tread({{at(0), at(1)}, {at(2), at(3)}, at(4), at(5), at(6), 0}); });
    });
    // And per ring on the water: place, first radius, slope, length of the wave, foam and life.
    renderer.set_function("ripple", [](Renderer& renderer, const sol::table& numbers) {
        eachRow<7>(numbers, [&](const auto& at, std::size_t) { renderer.ripple({{at(0), at(1)}, at(2), at(3), at(4), at(5), at(6), 0}); });
    });
    renderer.set_function("showLawn", &Renderer::showLawn);
    // Four numbers per vertex of the tile: height, cover, colour and length of the blades.
    renderer.set_function("lawn", [](Renderer& renderer, float x, float z, sol::table values) {
        std::vector<Vector4> samples(values.size() / 4);
        for (std::size_t i = 1; auto& sample : samples) {
            const auto next = [&] { return values.raw_get<float>(i++); };
            sample = {next(), next(), next(), next()};
        }
        renderer.lawn(x, z, samples);
    });
    renderer.set_function("illuminate", &Renderer::illuminate);
    renderer.set_function("shadowSize", &Renderer::shadowSize);
    renderer.set_function("lampShadows", &Renderer::lampShadows);
    renderer.set_function("grain", &Renderer::grain);
    renderer.set_function("beginLamp", &Renderer::beginLamp);
    renderer.set_function("endLamp", &Renderer::endLamp);
    renderer.set_function("beginMovers", &Renderer::beginMovers);
    renderer.set_function("endMovers", &Renderer::endMovers);
    renderer.set_function("castMovers", &Renderer::castMovers);
    renderer.set_function("halos", &Renderer::halos);
    renderer.set_function("contact", &Renderer::contact);
    renderer.set_function("atmosphere", &Renderer::atmosphere);
    renderer.set_function("lightning", &Renderer::lightning);
    renderer.set_function("rainbow", &Renderer::rainbow);
    renderer.set_function("snow", &Renderer::snow);
    renderer.set_function("moon", &Renderer::moon);
    // Strength of the hot air above the ground and its height, then eight numbers per column: place, way, width, power.
    renderer.set_function("heat", [](Renderer& renderer, float strength, float ground, const sol::table& numbers) {
        std::vector<HotAir> columns(numbers.size() / 8);
        for (std::size_t i = 1; auto& air : columns) {
            const auto next = [&] { return numbers.raw_get<float>(i++); };
            air = {{next(), next(), next()}, {next(), next(), next()}, next(), next()};
        }
        renderer.heat(strength, ground, std::move(columns));
    });
    // Light around the low sun and haze, light on high clouds and their cover, share of flakes, see frame.glsl.
    renderer.set_function("mood", [](Renderer& renderer, const sol::table& numbers) {
        const auto at = [&](int i) { return numbers.get<float>(i); };
        renderer.mood({at(1), at(2), at(3), at(4)}, {at(5), at(6), at(7), at(8)}, at(9));
    });
    // The five values of the weather between the fronts, then twelve numbers per front, see frame.glsl. Without the last
    // argument only the sea follows them.
    renderer.set_function("fronts", [](Renderer& renderer, const sol::table& between, const sol::table& list,
                                        sol::optional<bool> shown) {
        std::vector<float> numbers(std::min<std::size_t>(list.size(), 12 * rpc::frontLimit));
        for (std::size_t i = 0; i < numbers.size(); ++i) numbers[i] = list.raw_get<float>(i + 1);
        const auto at = [&](int i) { return between.get<float>(i); };
        renderer.fronts({at(1), at(2), at(3), at(4)}, at(5), numbers, shown.value_or(true));
    });
    renderer.set_function("beginReflection", [](Renderer& renderer, float height, sol::optional<int> width) {
        return renderer.beginReflection(height, std::clamp(width.value_or(640), 640, 1920));
    });
    // The glass on the wall and its part of the picture, then the mirrored camera and the widest image.
    renderer.set_function("beginGlass", [](Renderer& renderer, sol::table glass, sol::table camera, float fov,
                                           int widest, float seconds, sol::optional<float> farPlane) {
        const auto at = [&](const char* name) { return glass.get<float>(name); };
        const sol::table eye = camera["eye"], target = camera["target"];
        const auto place = [](const sol::table& point, const char* name) { return point.get<double>(name); };
        return renderer.beginGlass({{at("nx"), at("nz")},
                                    at("depth"),
                                    at("left"),
                                    at("right"),
                                    at("bottom"),
                                    at("top"),
                                    at("share")},
                                   place(eye, "x"), place(eye, "y"), place(eye, "z"), place(target, "x"),
                                   place(target, "y"), place(target, "z"), fov, widest, seconds, farPlane,
                                   camera.get_or("roll", 0.0f));
    });
    renderer.set_function("endReflection", &Renderer::endReflection);
    renderer.set_function("particles", &Renderer::particles);
    renderer.set_function("runoff", &Renderer::runoff);
    renderer.set_function("draw", &Renderer::draw);
    renderer.set_function("weathered", &Renderer::weathered);
    renderer.set_function("attach", &Renderer::attach);
    renderer.set_function("objects", &Renderer::objects);
    renderer.set_function("group", [](Renderer& renderer, ObjectGroups& groups) { return groups.draw(renderer); });
    renderer.set_function("submit", &Renderer::submit);
    renderer.set_function("finish", &Renderer::finish);
    renderer.set_function("project", &Renderer::project);
}
} // namespace rpc
