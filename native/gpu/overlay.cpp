#include "graphics/color.hpp"
#include "graphics/tiles.hpp"
#include "modules.hpp"
#include "paint.hpp"
#include "typeface.hpp"

#include <sol/sol.hpp>

#include <memory>

void rpc::bindOverlay(sol::state& lua) {
    auto overlay = lua.create_named_table("overlay");
    const auto painter = std::make_shared<gpu::Painter>();
    auto tiles = bindTiles(overlay);
    tiles.set_function("sign", [painter](const Tiles& sheet, int index, float x, float y, float z,
                                         float w, float h, float yaw, uint32_t rgb) {
        sheet.sign(*painter, index, {x,y,z}, w, h, yaw, rgb);
    });
    overlay.set_function("clear", [](uint32_t rgb) { gpu::clear(color(rgb)); });
    overlay.set_function("clip", &gpu::scissor);
    overlay.set_function("unclip", &gpu::unclip);
    overlay.set_function("push", &gpu::Painter::push, painter);
    overlay.set_function("pop", &gpu::Painter::pop, painter);
    overlay.set_function("line3d", &gpu::Painter::line3d, painter);
    overlay.set_function("beginSigns", &gpu::Painter::beginSigns, painter);
    overlay.set_function("endSigns", &gpu::Painter::endSigns, painter);
    overlay.set_function("depth", &gpu::Painter::depth, painter);
    overlay.set_function("glow", &gpu::Painter::glow, painter);
    overlay.set_function("rect", &gpu::Painter::rect, painter);
    overlay.set_function("circle", &gpu::Painter::circle, painter);
    overlay.set_function("line", &gpu::Painter::line, painter);
    overlay.set_function("triangle", &gpu::Painter::triangle, painter);
    overlay.set_function("arc", &gpu::Painter::arc, painter);
    overlay.set_function("file", &FileExists);
    auto load = [painter](const std::string& path) { return std::make_unique<gpu::Typeface>(path, painter); };
    auto font = overlay.new_usertype<gpu::Typeface>("Font", sol::factories(load));
    font.set_function("draw", &gpu::Typeface::draw);
    font.set_function("width", &gpu::Typeface::width);
    font.set_function("sign", &gpu::Typeface::sign);
}
