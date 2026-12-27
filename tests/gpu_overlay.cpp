// Run from the project root. Optional font paths enable a direct comparison with raylib's CPU rasterizer.
#include "gpu/canvas.hpp"
#include "modules.hpp"

#include <sol/sol.hpp>

#include <algorithm>
#include <array>
#include <cmath>
#include <iostream>
#include <set>
#include <stdexcept>
#include <tuple>
#include <vector>

namespace {
using rpc::gpu::Atlas;
using rpc::gpu::Ink;

struct Batch {
    std::vector<Ink> vertices;
    Atlas atlas;
    bool world, depth;
};

std::vector<Batch> batches;
std::set<Atlas> textures;
std::vector<unsigned char> coverage;
int atlasWidth = 0, atlasHeight = 0;
Atlas nextAtlas = 1;
Color background{};
std::array<int, 4> clip{};
bool clipped = false;
Vector3 a{}, b{};
Color lineColor{};
bool lineDepth = false;

void check(bool ok, const char* message) {
    if (!ok) throw std::runtime_error(message);
}

bool near(float a, float b) {
    return std::abs(a - b) < 0.00001f;
}

bool at(const Ink& vertex, float x, float y, float z = 0) {
    const auto p = vertex.position;
    return near(p.x, x) && near(p.y, y) && near(p.z, z);
}
} // namespace

namespace rpc::gpu {
Atlas makeAtlas(int width, int height, const unsigned char* rgba) {
    bool opaque = false, transparent = false;
    atlasWidth = width;
    atlasHeight = height;
    coverage.resize(width * height);
    for (int i = 0; i < width * height; ++i) {
        const auto* p = rgba + i * 4;
        check(p[0] == 255 && p[1] == 255 && p[2] == 255, "Atlas RGB must stay white");
        coverage[i] = p[3];
        opaque |= p[3] == 255;
        transparent |= p[3] == 0;
    }
    check(opaque && transparent, "Missing glyph coverage");
    textures.insert(nextAtlas);
    return nextAtlas++;
}

void freeAtlas(Atlas atlas) {
    check(textures.erase(atlas) == 1, "Invalid atlas release");
}

void paint(std::span<const Ink> vertices, Atlas atlas, bool world, bool depth) {
    check(!vertices.empty() && vertices.size() % 3 == 0, "Invalid triangle batch");
    check(!atlas || textures.contains(atlas), "Drawing with an invalid atlas");
    for (const auto& [p, uv, color] : vertices) {
        check(std::isfinite(p.x + p.y + p.z), "Nonfinite position");
        check(uv.x >= 0 && uv.x <= 1 && uv.y >= 0 && uv.y <= 1, "UV outside atlas");
    }
    batches.push_back({{vertices.begin(), vertices.end()}, atlas, world, depth});
}

void scissor(int x, int y, int width, int height) {
    clip = {x, y, width, height};
    clipped = true;
}

void unclip() {
    clipped = false;
}

void clear(Color color) {
    background = color;
}

Vector3 eye() {
    return {2048, 24, -4096};
}

void stroke(Vector3 from, Vector3 to, Color color, bool depth) {
    a = from;
    b = to;
    lineColor = color;
    lineDepth = depth;
}
} // namespace rpc::gpu

namespace {
void shapes(sol::state& lua) {
    lua.script(R"(
        overlay.clear(0x123456)
        overlay.push(10, 20, 2)
        overlay.push(4, -2, 0.5)
        overlay.clip(6, 8, 60, 35)
        overlay.rect(1, 2, 8, 6, 0, 0x80456789)
        overlay.pop()
        overlay.glow(5, 6, 8, 3, 0x70347478)
        overlay.pop()
        overlay.line(1, 5, 9, 5, 4, 0xffffff)
        overlay.arc(2, 3, 8, 2, 90, 0, 0xffffff)
        overlay.arc(0, 0, 8, 11, 0, 90, 0xffffff)
        overlay.triangle(1, 1, 3, 1, 3, 3, 0xffffff)
        overlay.circle(0, 0, 3, 0xffffff)
        overlay.rect(0, 0, 10, 10, 80, 0xffffff)
        overlay.rect(0, 0, -1, 5, 0, 0)
        overlay.glow(0, 0, 4, 0, 0)
        overlay.line(1, 1, 1, 1, 3, 0)
        overlay.arc(0, 0, 8, 4, 10, 10, 0)
    )");
    check(background.r == 0x12 && background.b == 0x56 && background.a == 255, "Wrong clear color");
    check(clipped && clip == std::array{6, 8, 60, 35}, "Scissor was transformed twice");
    lua.script("overlay.unclip()");
    check(!clipped && batches.size() == 8, "Unexpected shape count or clip state");
    for (const auto& batch : batches)
        check(!batch.atlas && !batch.world && !batch.depth, "Wrong HUD pass");
    const auto& rect = batches[0].vertices;
    check(rect.size() == 6 && at(rect[0], 19, 18) && at(rect[2], 27, 24), "Nested transforms");
    const auto tint = rect[0].color;
    check(tint.r == 0x45 && tint.g == 0x67 && tint.b == 0x89 && tint.a == 0x80, "Changed sRGB color");
    const auto& glow = batches[1].vertices;
    check(glow.size() == 108 && at(glow[0], 20, 32) && at(glow[2], 36, 32) && at(glow[25], 20, 38),
          "Elliptical glow");
    check(glow[0].color.a == 0x70 && glow[1].color.a == 0 && glow[1].color.r == 0x34, "Glow falloff");
    check(at(batches[2].vertices[0], 1, 3) && at(batches[2].vertices[2], 9, 7), "Line width");
    const auto& arc = batches[3].vertices;
    check(arc.size() == 192 && at(arc[0], 10, 3) && at(arc[1], 8, 3) && at(arc.back(), 2, 11), "Ring");
    check(batches[4].vertices.size() == 96 && at(batches[4].vertices[0], 0, 0), "Filled arc");
    check(at(batches[5].vertices[1], 3, 3), "Triangle winding");
    check(batches[6].vertices.size() == 108 && at(batches[6].vertices[2], 3, 0), "Circle");
    for (const auto& v : batches[7].vertices) {
        check(std::hypot(v.position.x - 5, v.position.y - 5) <= 5.00001f, "Corner radius not clamped");
    }
}

void text(sol::state& lua) {
    batches.clear();
    lua.script(R"(
        local f = overlay.Font.new("")
        assert(f:width("AB", 10, 2) == 14 and f:width("", 50, 5) == 0)
        overlay.push(11, 17, 1.5)
        f:draw("A \tA\nA", 1, 2, 10, 0x7effff00, 1)
        overlay.pop()
        f:draw("?", 0, 0, 10, 0xffffff, 0)
        f:draw("€", 0, 0, 10, 0xffffff, 0)
        f:draw(" \t\n", 0, 0, 10, 0xffffff, 0)
    )");
    check(batches.size() == 3 && batches[0].atlas && !batches[0].world, "Text batching");
    const auto& text = batches[0].vertices;
    check(text.size() == 18 && at(text[0], 12.5f, 20) && at(text[6], 39.5f, 20) && at(text[12], 12.5f, 38),
          "Whitespace or baseline changed");
    check(text[0].color.a == 0x7e && text[0].uv.y < text[1].uv.y, "Glyph tint or vertical UV");
    const auto question = batches[1].vertices[0].uv, missing = batches[2].vertices[0].uv;
    check(question.x == missing.x && question.y == missing.y, "Missing glyph fallback");
    lua.collect_garbage();
    check(textures.empty(), "Font atlas survived garbage collection");
}

// Use a small, independent charset for the same CPU metrics as the legacy 52 px font.
void metrics(sol::state& lua, const char* path) {
    constexpr int codes[] = {32, 63, 65, 183, 196, 214, 215, 220, 223, 228, 246, 252};
    constexpr auto sample = "ÄÖÜ äöü ß · × A";
    int bytes = 0;
    auto* data = LoadFileData(path, &bytes);
    check(data, "Could not read reference font");
    Font font{};
    font.baseSize = 52;
    font.texture.id = 1;
    font.glyphs = LoadFontData(data, bytes, 52, codes, std::size(codes), FONT_DEFAULT, &font.glyphCount);
    UnloadFileData(data);
    check(font.glyphs && font.glyphCount > 0, "Could not load reference metrics");
    std::array<Rectangle, std::size(codes)> rects{};
    font.recs = rects.data();
    for (int i = 0; i < font.glyphCount; ++i)
        rects[i].width = float(font.glyphs[i].image.width);
    const auto expected = MeasureTextEx(font, sample, 19.5f, 0.75f).x;
    const auto first = font.glyphs[GetGlyphIndex(font, 196)];
    const auto* pixels = static_cast<const unsigned char*>(first.image.data);
    check(pixels, "Missing reference glyph");
    const std::vector<unsigned char> alpha(pixels, pixels + first.image.width * first.image.height);
    UnloadFontData(font.glyphs, font.glyphCount);

    lua["fontPath"] = path;
    lua["sample"] = sample;
    batches.clear();
    const float actual = lua.script(R"(
        local face = overlay.Font.new(fontPath)
        face:draw(sample, 10, 20, 19.5, 0xffffff, 0.75)
        return face:width(sample, 19.5, 0.75)
    )");
    check(actual == expected, "Latin-1 text width differs from raylib");
    check(batches.size() == 1 && batches[0].vertices.size() == 60, "UTF-8 glyph count");
    const auto& origin = batches[0].vertices[0];
    check(at(origin, 10 + (first.offsetX - 4) * 0.375f, 20 + (first.offsetY - 4) * 0.375f),
          "Padded glyph origin");
    const int left = std::lround(origin.uv.x * atlasWidth) + 4;
    const int top = std::lround(origin.uv.y * atlasHeight) + 4;
    for (int y = 0; y < first.image.height; ++y) {
        for (int x = 0; x < first.image.width; ++x) {
            check(coverage.at((top + y) * atlasWidth + left + x) == alpha[y * first.image.width + x],
                  "Glyph UV or alpha differs from raylib");
        }
    }
}

auto buttonBounds() {
    check(batches.size() >= 2 && batches.back().atlas, "Button label missing");
    const auto& button = batches[batches.size() - 2];
    check(!button.atlas && !button.world && clipped, "Button background or clip missing");
    const auto& v = button.vertices;
    const auto [left, right] = std::minmax_element(
        v.begin(), v.end(), [](const Ink& a, const Ink& b) { return a.position.x < b.position.x; });
    const auto [top, bottom] = std::minmax_element(
        v.begin(), v.end(), [](const Ink& a, const Ink& b) { return a.position.y < b.position.y; });
    const float x = left->position.x, y = top->position.y, r = right->position.x, b = bottom->position.y;
    check(std::floor(x) == clip[0] && std::floor(y) == clip[1] && std::ceil(r - x) == clip[2] &&
              std::ceil(b - y) == clip[3],
          "Scissor and device transform disagree");
    return std::tuple{x, y, r, b};
}

void signPlanes(float centerZ, float cameraZ) {
    check(batches.size() == 6, "Expected three lines on each face");
    for (int i = 0; i < 6; ++i) {
        const auto& batch = batches[i];
        check(batch.atlas && batch.world && batch.depth, "Sign pass needs depth testing");
        const auto& q = batch.vertices;
        const float side = i < 3 ? -1 : 1;
        const float z = (centerZ + side * 0.102f) - cameraZ;
        for (const auto& v : q)
            check(near(v.position.z, z), "Glyph drifted off the sign plane");
        check((q[2].position.x - q[0].position.x) * side > 0 && q[1].position.y < q[0].position.y,
              "Mirrored sign");
    }
    batches.clear();
}

void world(sol::state& lua) {
    batches.clear();
    lua.set_function("signPlanes", &signPlanes);
    lua.set_function("buttonBounds", &buttonBounds);
    lua.script_file("tests/gpu_overlay.lua");
    batches.clear();
    lua.script(R"(
        local face = overlay.Font.new("")
        face:sign("AB", 2049, 26, -4093, 0.5, 0, 0xffffff, 0.2)
        overlay.depth(false)
        face:sign("AÜ", 2049, 26, -4093, 0.4, math.pi / 2, 0x123456, 0.05)
        overlay.line3d(2049, 26, -4093, 2050, 27, -4092, 0x80402010)
    )");
    check(batches.size() == 2, "Unexpected world batches");
    const auto& centered = batches.front().vertices;
    check(centered.size() == 12 && at(centered[0], 0.65f, 2.25f, 3) && at(centered[8], 1.35f, 1.75f, 3),
          "Sign centering or tracking");
    const auto& rotated = batches.back();
    check(rotated.world && !rotated.depth && rotated.vertices.size() == 12, "Sign depth or umlaut");
    for (const auto& v : rotated.vertices)
        check(near(v.position.x, 1), "Stale eye after endSigns");
    check(rotated.vertices[2].position.z < rotated.vertices[0].position.z, "Positive yaw");
    check(!lineDepth && lineColor.a == 128 && a.x == 1 && a.y == 2 && a.z == 3 && b.x == 2 && b.y == 3 &&
              b.z == 4,
          "Camera-relative guide");
    lua.script("overlay.depth(true) overlay.line3d(0, 0, 0, 1, 1, 1, 0)");
    check(lineDepth, "Depth restore");
}
} // namespace

int main(int argc, char** argv) {
    try {
        {
            sol::state lua;
            lua.open_libraries(sol::lib::base, sol::lib::package, sol::lib::table, sol::lib::string,
                               sol::lib::math);
            rpc::bindOverlay(lua);
            shapes(lua);
            text(lua);
            for (int i = 1; i < argc; ++i)
                metrics(lua, argv[i]);
            world(lua);
        }
        check(textures.empty(), "Lua shutdown leaked atlases");
        std::cout << "PASS gpu_overlay\n";
    } catch (const std::exception& error) {
        std::cerr << error.what() << '\n';
        return 1;
    }
}
