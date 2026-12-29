#include "color.hpp"
#include "tiles.hpp"
#include "modules.hpp"

#include <rlgl.h>
#include <sol/sol.hpp>

#include <algorithm>
#include <array>
#include <cmath>
#include <numeric>
#include <string>

namespace {
// Retina scale can differ from a hidden window's actual framebuffer, especially after changing displays.
void clip(int x, int y, int width, int height) {
    const auto scaleX = static_cast<double>(GetRenderWidth()) / GetScreenWidth();
    const auto scaleY = static_cast<double>(GetRenderHeight()) / GetScreenHeight();
    const int left = static_cast<int>(std::lround(x * scaleX));
    const int right = static_cast<int>(std::lround((x + width) * scaleX));
    const int top = static_cast<int>(std::lround(y * scaleY));
    const int bottom = static_cast<int>(std::lround((y + height) * scaleY));
    rlDrawRenderBatchActive();
    rlEnableScissorTest();
    rlScissor(left, GetRenderHeight() - bottom, right - left, bottom - top);
}

// Match the camera-relative world pass. Keep the depth test, but do not write transparent glyph margins.
struct SignPass {
    Matrix saved{};
    Vector3 eye{};

    void begin(float x, float y, float z) {
        rlDrawRenderBatchActive();
        saved = rlGetMatrixModelview();
        eye = {x, y, z};
        auto rotation = saved;
        rotation.m12 = rotation.m13 = rotation.m14 = 0;
        rlSetMatrixModelview(rotation);
        rlDisableDepthMask();
    }

    void finish() {
        rlDrawRenderBatchActive();
        rlEnableDepthMask();
        rlSetMatrixModelview(saved);
        eye = {};
    }
};

SignPass signs;

class Typeface {
  public:
    explicit Typeface(const std::string& path) {
        std::array<int, 191> glyphs;
        std::iota(glyphs.begin(), glyphs.begin() + 95, 32);
        std::iota(glyphs.begin() + 95, glyphs.end(), 160);
        font = FileExists(path.c_str()) ? LoadFontEx(path.c_str(), 52, glyphs.data(), glyphs.size())
                                        : GetFontDefault();
        if (font.texture.id != GetFontDefault().texture.id) {
            GenTextureMipmaps(&font.texture);
            SetTextureFilter(font.texture, TEXTURE_FILTER_TRILINEAR);
        }
    }

    Typeface(const Typeface&) = delete;
    Typeface& operator=(const Typeface&) = delete;
    ~Typeface() { UnloadFont(font); }

    float width(const std::string& text, float size, float spacing) const {
        return MeasureTextEx(font, text.c_str(), size, spacing).x;
    }

    void draw(const std::string& text, float x, float y, float size, uint32_t rgb, float spacing) const {
        DrawTextEx(font, text.c_str(), {x, y}, size, spacing, rpc::color(rgb));
    }

    void sign(const std::string& text, float x, float y, float z, float size, float yaw, uint32_t rgb,
              float tracking) const {
        const float spacing = font.baseSize * tracking;
        const float scale = size / font.baseSize;
        const auto w = width(text, static_cast<float>(font.baseSize), spacing);
        rlPushMatrix();
        rlTranslatef(x - signs.eye.x, y - signs.eye.y, z - signs.eye.z);
        rlRotatef(yaw * RAD2DEG, 0, 1, 0);
        // Raylib stacks 2D glyphs along Z. All letters belong on the same physical sign plane.
        rlScalef(scale, -scale, 0.0f);
        draw(text, -w / 2, -font.baseSize / 2.0f, static_cast<float>(font.baseSize), rgb, spacing);
        rlPopMatrix();
    }

  private:
    Font font;
};
} // namespace

void rpc::bindOverlay(sol::state& lua) {
    auto overlay = lua.create_named_table("overlay");
    auto tiles = bindTiles(overlay);
    tiles.set_function("sign", [](const Tiles& sheet, int index, float x, float y, float z,
                                  float w, float h, float yaw, uint32_t rgb) {
        rlPushMatrix();
        rlTranslatef(x - signs.eye.x, y - signs.eye.y, z - signs.eye.z);
        rlRotatef(yaw * RAD2DEG, 0, 1, 0);
        rlScalef(1, -1, 0);
        sheet.draw(index, -w/2, -h/2, w, h, rgb);
        rlPopMatrix();
    });
    overlay.set_function("clear", [](uint32_t rgb) { ClearBackground(color(rgb)); });
    overlay.set_function("clip", &clip);
    overlay.set_function("unclip", &EndScissorMode);
    overlay.set_function("push", [](float x, float y, float scale) {
        rlPushMatrix();
        rlTranslatef(x, y, 0);
        rlScalef(scale, scale, 1);
    });
    overlay.set_function("pop", &rlPopMatrix);
    overlay.set_function("line3d", [](float x, float y, float z, float bx, float by, float bz, uint32_t rgb) {
        DrawLine3D({x, y, z}, {bx, by, bz}, color(rgb));
    });
    overlay.set_function("beginSigns", &SignPass::begin, &signs);
    overlay.set_function("endSigns", &SignPass::finish, &signs);
    overlay.set_function("depth", [](bool enabled) {
        rlDrawRenderBatchActive();
        if (enabled)
            rlEnableDepthTest();
        else
            rlDisableDepthTest();
    });
    overlay.set_function("glow", [](float x, float y, float rx, float ry, uint32_t rgb) {
        if (rx <= 0 || ry <= 0) return;
        const auto inner = color(rgb);
        const Color outer{inner.r, inner.g, inner.b, 0};
        rlPushMatrix();
        rlTranslatef(x, y, 0);
        rlScalef(1, ry / rx, 1);
        DrawCircleGradient({0, 0}, rx, inner, outer);
        rlPopMatrix();
    });
    overlay.new_usertype<Typeface>("Font", sol::constructors<Typeface(const std::string&)>(), "draw",
                                   &Typeface::draw, "width", &Typeface::width, "sign", &Typeface::sign);
    overlay.set_function("rect", [](float x, float y, float w, float h, float radius, uint32_t rgb) {
        const Rectangle rect{x, y, w, h};
        if (w <= 0 || h <= 0) return;
        if (radius > 0)
            DrawRectangleRounded(rect, std::min(1.0f, 2 * radius / std::min(w, h)), 8, color(rgb));
        else
            DrawRectangleRec(rect, color(rgb));
    });
    overlay.set_function("circle",
                         [](float x, float y, float r, uint32_t rgb) { DrawCircleV({x, y}, r, color(rgb)); });
    overlay.set_function("line", [](float x, float y, float x2, float y2, float width, uint32_t rgb) {
        DrawLineEx({x, y}, {x2, y2}, width, color(rgb));
    });
    overlay.set_function("triangle",
                         [](float x, float y, float bx, float by, float cx, float cy, uint32_t rgb) {
                             const Vector2 a{x, y}, b{bx, by}, c{cx, cy};
                             const bool clockwise = (bx - x) * (cy - y) > (by - y) * (cx - x);
                             DrawTriangle(a, clockwise ? c : b, clockwise ? b : c, color(rgb));
                         });
    overlay.set_function("arc",
                         [](float x, float y, float r, float width, float from, float to, uint32_t rgb) {
                             DrawRing({x, y}, r - width, r, from, to, 32, color(rgb));
                         });
    overlay.set_function("file", &FileExists);
}
