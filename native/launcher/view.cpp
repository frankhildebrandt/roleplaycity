#include "view.hpp"

#include <cmath>
#include <string>

namespace launcher {
namespace {
constexpr Color night = 0x081823, paper = 0xfff7e1, gold = 0xffca7d, tide = 0x70ded1, muted = 0xb6cbd2;
constexpr Box button{648, 504, 268, 56};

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
        return {"Spielstart", "Bitte warten", tide};
    case Phase::error:
        return {"Start unterbrochen", "Erneut versuchen", 0xff9781};
    case Phase::exit:
        return {};
    }
    return {};
}

void scene(Painter& p) {
    p.fill({0, 0, width, height}, night);
    p.picture(false, {47, -60, 1060, 696});
    p.fade({47, 0, 615, 468}, true, 1, 0);
    p.fade({0, 0, width, 155}, false, 0.63f, 0);
    p.fade({0, 309, width, 159}, false, 0, 1);
    p.picture(true, {40, 31, 51, 51});
    p.text("RoleplayCity", {103, 41, 276, 35}, Font::bold, 23, paper);
    p.ring(818, 54, 6, 0, 360, paper);
    p.triangle(818, 58, true, paper);
    p.text("Lindenkai", {836, 45, 114, 28}, Font::bold, 17, paper);
    p.fill({44, 305, 38, 2}, gold);
    p.text("W I L L K O M M E N   A U F", {95, 297, 300, 28}, Font::bold, 14, gold);
    p.text("Lindenholm", {40, 322, 730, 124}, Font::title, 70, paper);
}

void drawButton(Painter& p, const Status& state, Caption info, bool hover, float angle) {
    const bool active = state.action();
    p.fill(button, active ? (hover ? paper : gold) : 0x182833, 9);
    std::string label = info.button;
    Box area{button.x, button.y + 16, button.w, 32};
    if (state.phase == Phase::download) {
        label = "Download  ·  " + std::to_string(std::lround(100 * state.progress)) + " %";
    } else if (state.phase == Phase::ready || state.phase == Phase::auth) {
        area.x += 13;
        if (state.phase == Phase::ready)
            p.triangle(742, 532, false, night);
        else
            p.ring(729, 532, 7, angle, 265, muted);
    } else if (active) {
        area.x -= 13;
        p.text("→", {hover ? 874.f : 871.f, 516, 29, 34}, Font::bold, 23, night, true);
    }
    p.text(label, area, Font::bold, 18, active ? night : info.accent, true);
}
} // namespace

void draw(Painter& p, const Status& state, bool hover, float angle) {
    if (state.phase == Phase::exit) return;
    scene(p);
    const auto info = caption(state.phase);
    p.fill({0, 468, width, height - 468}, night);
    p.fill({44, 467, width - 88, 1}, 0x2d3940);
    if (state.phase == Phase::download) p.fill({44, 465, (width - 88) * state.progress, 4}, tide);
    p.text(info.title, {44, 493, 566, 32}, Font::bold, 20, info.accent);
    p.text(state.message, {44, 525, 566, 68}, Font::body, 17, muted);
    drawButton(p, state, info, hover, angle);
}

void Panel::point(float x, float y, float w, float h) {
    if (w <= 0 || h <= 0) return;
    x *= width / w;
    y *= height / h;
    const bool over = state.action() && x >= button.x && x < button.x + button.w && y >= button.y &&
                      y < button.y + button.h;
    dirty |= over != hover;
    hover = over;
}

bool Panel::poll() {
    const auto before = state;
    if (!input.poll(state)) return false;
    dirty |= before.phase != state.phase || before.progress != state.progress ||
             before.message != state.message || state.phase == Phase::auth;
    if (!state.action()) hover = false;
    return true;
}

bool Panel::activate() {
    const auto action = state.action();
    if (!action) return true;
    if (!Channel::send(action)) return false;
    if (state.phase == Phase::ready)
        state = {Phase::playing, 1, "Lindenholm wird gestartet …"};
    else
        state = {Phase::auth, 0, "Verbindung wird vorbereitet …"};
    hover = false;
    dirty = true;
    return true;
}
} // namespace launcher
