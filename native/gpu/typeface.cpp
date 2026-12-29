#include "typeface.hpp"
#include "graphics/color.hpp"
#include "paint.hpp"
#include "typeface_bitmap.hpp"

#include <algorithm>
#include <numeric>
#include <stdexcept>
#include <utility>

namespace rpc::gpu {
namespace {
// Match the old 52 px Latin-1 atlas, keeping only the metrics once the image is packed.
Image outline(Font& font, const char* path) {
    if (!FileExists(path) || !IsFileExtension(path, ".ttf;.otf")) return {};
    int bytes = 0;
    auto* file = LoadFileData(path, &bytes);
    if (!file) return {};
    std::array<int, 191> codes;
    std::iota(codes.begin(), codes.begin() + 95, 32);
    std::iota(codes.begin() + 95, codes.end(), 160);
    font.baseSize = 52;
    font.glyphPadding = 4;
    auto* data = LoadFontData(file, bytes, font.baseSize, codes.data(), static_cast<int>(codes.size()),
                              FONT_DEFAULT, &font.glyphCount);
    UnloadFileData(file);
    if (!data || font.glyphCount == 0) {
        UnloadFontData(data, font.glyphCount);
        return {};
    }

    Rectangle* rects = nullptr;
    auto image = GenImageFontAtlas(data, &rects, font.glyphCount, font.baseSize, font.glyphPadding, 0);
    if (!image.data || !rects) {
        MemFree(rects);
        UnloadImage(image);
        UnloadFontData(data, font.glyphCount);
        return {};
    }
    for (int i = 0; i < font.glyphCount; ++i) {
        const auto& g = data[i];
        font.glyphs[i] = {g.value, g.offsetX, g.offsetY, g.advanceX, {}};
    }
    std::copy_n(rects, font.glyphCount, font.recs);
    MemFree(rects);
    UnloadFontData(data, font.glyphCount);
    return image;
}

// Raylib normally creates this fallback at window initialization, which the SDL client skips.
Image fallback(Font& font) {
    auto image = GenImageColor(128, 128, {255, 255, 255, 0});
    auto* pixels = static_cast<Color*>(image.data);
    for (int i = 0; i < image.width * image.height; ++i) {
        if (bitmap::bits[i / 32] & (1u << (i % 32))) pixels[i].a = 255;
    }
    font.baseSize = 10;
    font.glyphCount = static_cast<int>(bitmap::widths.size());
    font.glyphPadding = 0;
    int x = 1, y = 1;
    for (int i = 0; i < font.glyphCount; ++i) {
        const int w = bitmap::widths[i];
        if (x + w + 1 >= image.width) {
            x = 1;
            y += font.baseSize + 1;
        }
        font.glyphs[i].value = 32 + i;
        font.recs[i] = {float(x), float(y), float(w), float(font.baseSize)};
        x += w + 1;
    }
    return image;
}
} // namespace

// MeasureTextEx checks for a nonzero texture ID. The canvas atlas supplies that ID and owns the texture.
Typeface::Typeface(const std::string& path, std::shared_ptr<Painter> painter) : painter(std::move(painter)) {
    font.glyphs = glyphs.data();
    font.recs = rectangles.data();
    auto image = outline(font, path.c_str());
    if (!image.data) image = fallback(font);
    std::unique_ptr<Color, decltype(&UnloadImageColors)> pixels(LoadImageColors(image), UnloadImageColors);
    UnloadImage(image);
    if (!pixels) throw std::runtime_error("Could not rasterize font " + path);
    const auto id =
        makeAtlas(image.width, image.height, reinterpret_cast<const unsigned char*>(pixels.get()));
    if (!id) throw std::runtime_error("Could not create font atlas " + path);
    font.texture = {id, image.width, image.height, 1, PIXELFORMAT_UNCOMPRESSED_R8G8B8A8};
}

Typeface::~Typeface() {
    freeAtlas(font.texture.id);
}

float Typeface::width(const std::string& text, float size, float spacing) const {
    return MeasureTextEx(font, text.c_str(), size, spacing).x;
}

// Include the atlas padding in both rectangles so linear filtering samples the transparent border.
void Typeface::glyph(int index, Vector2 position, float scale, Color tint) {
    const auto& g = font.glyphs[index];
    const auto& r = font.recs[index];
    const float pad = font.glyphPadding;
    const float left = position.x + g.offsetX * scale - pad * scale;
    const float top = position.y + g.offsetY * scale - pad * scale;
    const float right = left + (r.width + 2 * pad) * scale;
    const float bottom = top + (r.height + 2 * pad) * scale;
    const float u = (r.x - pad) / font.texture.width, v = (r.y - pad) / font.texture.height;
    const float u2 = (r.x + r.width + pad) / font.texture.width;
    const float v2 = (r.y + r.height + pad) / font.texture.height;
    const Ink a{{left, top, 0}, {u, v}, tint}, b{{left, bottom, 0}, {u, v2}, tint};
    const Ink c{{right, bottom, 0}, {u2, v2}, tint}, d{{right, top, 0}, {u2, v}, tint};
    vertices.insert(vertices.end(), {a, b, c, a, c, d});
}

// Match DrawTextEx advances, tabs and the default two-pixel line gap in untransformed coordinates.
void Typeface::layout(const std::string& text, Vector2 start, float size, Color tint, float spacing) {
    vertices.clear();
    const float scale = size / font.baseSize;
    float x = 0, y = 0;
    for (const char* p = text.c_str(); *p;) {
        int bytes = 0;
        const int code = GetCodepointNext(p, &bytes);
        p += bytes;
        if (code == '\n') {
            x = 0;
            y += size + 2;
            continue;
        }
        const int index = GetGlyphIndex(font, code);
        if (code != ' ' && code != '\t') glyph(index, {start.x + x, start.y + y}, scale, tint);
        const int advance = font.glyphs[index].advanceX;
        x += (advance ? advance : font.recs[index].width) * scale + spacing;
    }
}

void Typeface::draw(const std::string& text, float x, float y, float size, uint32_t rgb, float spacing) {
    layout(text, {x, y}, size, color(rgb), spacing);
    painter->screen(vertices, font.texture.id);
}

void Typeface::sign(const std::string& text, float x, float y, float z, float size, float yaw, uint32_t rgb,
                    float tracking, std::optional<float> glow) {
    const float base = font.baseSize, spacing = base * tracking;
    layout(text, {-width(text, base, spacing) / 2, -base / 2}, base, color(rgb), spacing);
    painter->sign(vertices, font.texture.id, {x, y, z}, size / base, yaw, glow.value_or(0));
}
} // namespace rpc::gpu
