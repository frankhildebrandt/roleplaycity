#pragma once

#include "modules.hpp"
#include "objects.hpp"

#include <sol/sol.hpp>
#include <memory>

namespace rpc {
template <class Renderer> void registerRenderer(sol::state& lua) {
    lua.new_usertype<StaticModel>("StaticModel", sol::constructors<StaticModel(const std::string&)>(),
                                  "release", &StaticModel::release, "prepare", &StaticModel::prepare);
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
    renderer.set_function("sight", &Renderer::sight);
    renderer.set_function("beginEffects", &Renderer::beginEffects);
    renderer.set_function("endEffects", &Renderer::endEffects);
    renderer.set_function("begin", &Renderer::begin);
    renderer.set_function("studio", &Renderer::studio);
    renderer.set_function("pose", &Renderer::pose);
    renderer.set_function("part", &Renderer::part);
    renderer.set_function("light", &Renderer::light);
    renderer.set_function("movingLight", &Renderer::movingLight);
    renderer.set_function("illuminate", &Renderer::illuminate);
    renderer.set_function("lampShadows", &Renderer::lampShadows);
    renderer.set_function("grain", &Renderer::grain);
    renderer.set_function("beginLamp", &Renderer::beginLamp);
    renderer.set_function("endLamp", &Renderer::endLamp);
    renderer.set_function("halos", &Renderer::halos);
    renderer.set_function("contact", &Renderer::contact);
    renderer.set_function("atmosphere", &Renderer::atmosphere);
    renderer.set_function("beginReflection", &Renderer::beginReflection);
    renderer.set_function("endReflection", &Renderer::endReflection);
    renderer.set_function("particles", &Renderer::particles);
    renderer.set_function("draw", &Renderer::draw);
    renderer.set_function("attach", &Renderer::attach);
    renderer.set_function("objects", &Renderer::objects);
    renderer.set_function("submit", &Renderer::submit);
    renderer.set_function("finish", &Renderer::finish);
    renderer.set_function("project", &Renderer::project);
}
} // namespace rpc
