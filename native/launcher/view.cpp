#include "view.hpp"
#include "status.hpp"

#include <rlgl.h>

#include <algorithm>
#include <array>
#include <cmath>
#include <numeric>
#include <string>

namespace launcher {
namespace {
constexpr Color night{8, 24, 35, 255};
constexpr Color paper{255, 247, 225, 255};
constexpr Color gold{255, 202, 125, 255};
constexpr Color tide{112, 222, 209, 255};
constexpr Color muted{182, 203, 210, 255};

Font loadFace(const char* apple, const char* windows, const char* linuxName, int size) {
    std::array<int, 196> codepoints;
    std::iota(codepoints.begin(), codepoints.begin() + 95, 32);
    std::iota(codepoints.begin() + 95, codepoints.begin() + 191, 160);
    constexpr std::array extras{0x2013, 0x2014, 0x201c, 0x201e, 0x2026};
    std::copy(extras.begin(), extras.end(), codepoints.begin() + 191);
    for (const auto& file : {"/System/Library/Fonts/Supplemental/" + std::string(apple),
                             "C:/Windows/Fonts/" + std::string(windows),
                             "/usr/share/fonts/truetype/dejavu/" + std::string(linuxName)}) {
        if (!FileExists(file.c_str())) continue;
        Font font = LoadFontEx(file.c_str(), size, codepoints.data(), static_cast<int>(codepoints.size()));
        if (font.texture.id == GetFontDefault().texture.id) continue;
        SetTextureFilter(font.texture, TEXTURE_FILTER_BILINEAR);
        return font;
    }
    return GetFontDefault();
}

void picture(Texture2D image, Rectangle area) {
    DrawTexturePro(image, {0, 0, static_cast<float>(image.width), static_cast<float>(image.height)}, area,
                   {0, 0}, 0, WHITE);
}

void text(Font face, const char* label, float x, float y, float size, Color color, float tracking = 0) {
    DrawTextEx(face, label, {x, y}, size, tracking, color);
}

// Keep UTF-8 characters intact and prefer breaking long status messages at spaces.
std::array<std::string, 2> wrap(Font face, const std::string& value, float size, float limit) {
    std::array<std::string, 2> lines;
    size_t index = 0;
    for (size_t row = 0; row < lines.size() && index < value.size(); ++row) {
        float width = 0;
        size_t end = index, space = index;
        while (end < value.size()) {
            int length = 0;
            const int glyph = GetGlyphIndex(face, GetCodepointNext(value.c_str() + end, &length));
            const auto advance = face.glyphs[glyph].advanceX;
            width += (advance ? advance : face.recs[glyph].width) * size / face.baseSize;
            if (value[end] == ' ') space = end;
            if (width > limit) break;
            end += length;
        }
        if (end < value.size() && space > index) end = space;
        lines[row] = value.substr(index, end - index);
        index = value.find_first_not_of(' ', end);
    }
    if (index < value.size()) lines.back() += "…";
    return lines;
}

struct Caption {
    const char* title;
    const char* button;
    Color accent;
};

Caption caption(Phase phase) {
    switch (phase) {
    case Phase::login:
        return {"Dein Zugang", "Mit Discord anmelden", gold};
    case Phase::auth:
        return {"Anmeldung", "Bitte warten", muted};
    case Phase::download:
        return {"Aktualisierung", "Download", tide};
    case Phase::ready:
        return {"Bereit zum Spielen", "Spielen", tide};
    case Phase::playing:
        return {"Schließen trennt die Spielverbindung", "Spiel läuft", tide};
    case Phase::error:
        return {"Start unterbrochen", "Erneut versuchen", {255, 151, 129, 255}};
    case Phase::exit:
        return {};
    }
    return {};
}

void drawButton(Font face, const Status& state, Caption info, bool hover) {
    constexpr auto box = View::button;
    constexpr float center = box.y + box.height / 2;
    const bool active = state.action();
    const auto fill = active ? (hover ? paper : gold) : Fade(muted, 0.09f);
    DrawRectangleRounded(box, 0.31f, 10, fill);
    const char* label = info.button;
    if (state.phase == Phase::download) label = TextFormat("Download  ·  %.0f %%", state.progress * 100);
    const bool leadingIcon = state.phase == Phase::ready || state.phase == Phase::auth;
    const float size = std::min(21.f, 21.f * 208 / MeasureTextEx(face, label, 21, 0).x);
    const auto width = MeasureTextEx(face, label, size, 0).x;
    const float left = std::round(box.x + (box.width - width) / 2);
    const float offset = leadingIcon ? 14 : active ? -14 : 0;
    text(face, label, left + offset, std::round(center - size / 2), size, active ? night : info.accent);
    if (state.phase == Phase::ready) {
        DrawTriangle({left - 13, center - 8}, {left - 13, center + 8}, {left, center}, night);
    } else if (state.phase == Phase::auth) {
        const auto angle = IsWindowHidden() ? 0.f : static_cast<float>(std::fmod(GetTime(), 1.2) * 300);
        DrawRing({left - 9, center}, 6, 8, angle, angle + 265, 24, muted);
    } else if (active) {
        const float x = left + width + (hover ? 6 : 3);
        DrawLineEx({x, center}, {x + 15, center}, 2, night);
        DrawLineEx({x + 9, center - 6}, {x + 15, center}, 2, night);
        DrawLineEx({x + 9, center + 6}, {x + 15, center}, 2, night);
    }
}
} // namespace

View::View()
    : photo(LoadTexture("assets/launcher/lindenkai.jpg")), logo(LoadTexture("assets/roleplaycity.png")),
      body(loadFace("Arial.ttf", "segoeui.ttf", "DejaVuSans.ttf", 36)),
      bold(loadFace("Arial Bold.ttf", "segoeuib.ttf", "DejaVuSans-Bold.ttf", 40)),
      title(loadFace("Georgia Bold.ttf", "georgiab.ttf", "DejaVuSerif-Bold.ttf", 144)) {
    if (IsTextureValid(photo)) SetTextureFilter(photo, TEXTURE_FILTER_BILINEAR);
    if (IsTextureValid(logo)) {
        GenTextureMipmaps(&logo);
        SetTextureFilter(logo, TEXTURE_FILTER_TRILINEAR);
    }
}

View::~View() {
    UnloadFont(title);
    UnloadFont(bold);
    UnloadFont(body);
    UnloadTexture(logo);
    UnloadTexture(photo);
}

bool View::loaded() const {
    return IsTextureValid(photo) && IsTextureValid(logo);
}

void View::scene() const {
    picture(photo, {47, -60, 1060, 696});
    DrawRectangleGradientH(47, 0, 615, 468, night, Fade(night, 0));
    DrawRectangleGradientV(0, 0, width, 155, Fade(night, 0.63f), Fade(night, 0));
    DrawRectangleGradientV(0, 309, width, 159, Fade(night, 0), night);
    picture(logo, {40, 31, 51, 51});
    text(bold, "RoleplayCity", 103, 43, 26, paper);

    DrawRing({818, 54}, 5, 7, 0, 360, 24, paper);
    DrawTriangle({812, 58}, {818, 66}, {824, 58}, paper);
    text(bold, "Lindenkai", 836, 46, 19, paper);

    DrawLineEx({44, 306}, {82, 306}, 2, gold);
    text(bold, "WILLKOMMEN AUF", 95, 298, 16, gold, 3.2f);
    text(title, "Lindenholm", 40, 321, 81, paper, -0.5f);
}

void View::footer(const Status& state, bool hover) const {
    const auto info = caption(state.phase);
    DrawRectangle(0, 468, width, height - 468, night);
    DrawRectangle(44, 467, width - 88, 1, Fade(paper, 0.15f));
    if (state.phase == Phase::download) {
        const float bar = std::round((width - 88) * state.progress);
        DrawRectangleRec({44, 465, bar, 4}, tide);
    }
    const auto lines = wrap(body, state.message, 19, 564);
    const float top = lines[1].empty() ? 502 : 495;
    text(bold, info.title, 44, top, 23, info.accent);
    text(body, lines[0].c_str(), 44, top + 32, 19, muted);
    text(body, lines[1].c_str(), 44, top + 54, 19, muted);
    drawButton(bold, state, info, hover);
}

void View::draw(const Status& state, bool hover) const {
    ClearBackground(night);
    rlPushMatrix();
    rlScalef(static_cast<float>(GetScreenWidth()) / width, static_cast<float>(GetScreenHeight()) / height, 1);
    scene();
    footer(state, hover);
    rlPopMatrix();
}
} // namespace launcher
