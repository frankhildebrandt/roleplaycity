#include "input.hpp"
#include "gamepad.hpp"
#include "swapchain.hpp"

#include <SDL3/SDL.h>
#include <raylib.h>
#include <sol/sol.hpp>

#include <array>
#include <bitset>
#include <cmath>
#include <utility>
#include <vector>

namespace {
struct Key {
    const char* name;
    int code;
    SDL_Scancode scan;
};

// Keep the Lua key numbers stable, including string.byte("W") on non-US layouts.
constexpr Key special[] = {
    {"left", KEY_LEFT, SDL_SCANCODE_LEFT},
    {"right", KEY_RIGHT, SDL_SCANCODE_RIGHT},
    {"up", KEY_UP, SDL_SCANCODE_UP},
    {"down", KEY_DOWN, SDL_SCANCODE_DOWN},
    {"ctrl", KEY_LEFT_CONTROL, SDL_SCANCODE_LCTRL},
    {"shift", KEY_LEFT_SHIFT, SDL_SCANCODE_LSHIFT},
    {"tab", KEY_TAB, SDL_SCANCODE_TAB},
    {"enter", KEY_ENTER, SDL_SCANCODE_RETURN},
    {"space", KEY_SPACE, SDL_SCANCODE_SPACE},
    {"escape", KEY_ESCAPE, SDL_SCANCODE_ESCAPE},
    {"delete", KEY_DELETE, SDL_SCANCODE_DELETE},
    {"backspace", KEY_BACKSPACE, SDL_SCANCODE_BACKSPACE},
    {"f1", KEY_F1, SDL_SCANCODE_F1},
    {"f2", KEY_F2, SDL_SCANCODE_F2},
    {"f3", KEY_F3, SDL_SCANCODE_F3},
    {"f4", KEY_F4, SDL_SCANCODE_F4},
    {"f5", KEY_F5, SDL_SCANCODE_F5},
    {"f6", KEY_F6, SDL_SCANCODE_F6},
    {"f7", KEY_F7, SDL_SCANCODE_F7},
    {"f8", KEY_F8, SDL_SCANCODE_F8},
    {"f9", KEY_F9, SDL_SCANCODE_F9},
    {"f12", KEY_F12, SDL_SCANCODE_F12},
};

int scancode(int code) {
    if (code >= 'A' && code <= 'Z') return SDL_SCANCODE_A + code - 'A';
    if (code >= '1' && code <= '9') return SDL_SCANCODE_1 + code - '1';
    if (code == '0') return SDL_SCANCODE_0;
    for (const auto& key : special)
        if (key.code == code) return key.scan;
    return SDL_SCANCODE_UNKNOWN;
}

bool button(SDL_MouseButtonFlags flags, int index) {
    constexpr std::array masks{SDL_BUTTON_LMASK, SDL_BUTTON_RMASK, SDL_BUTTON_MMASK, SDL_BUTTON_X1MASK,
                               SDL_BUTTON_X2MASK};
    return index >= 0 && index < static_cast<int>(masks.size()) && (flags & masks[index]);
}

struct Changes {
    std::bitset<SDL_SCANCODE_COUNT> pressed, repeated;
    SDL_MouseButtonFlags clicked{};
    SDL_FPoint delta{}, wheel{};
    std::vector<int> text;
    std::size_t next{};
    bool reading{};
};

SDL_Window* target{};
std::bitset<SDL_SCANCODE_COUNT> held;
SDL_MouseButtonFlags buttons{};
SDL_FPoint position{};
Changes frame;
float scaling = 1;
Uint64 warped{};

// Lose all held keys on blur. In particular, OS repeats must not reopen push-to-talk.
void release() {
    held.reset();
    buttons = 0;
    frame = {};
    rpc::gpu::gamepad::release();
}

bool focused() {
    return target && SDL_GetKeyboardFocus() == target;
}

bool captured() {
    return target && SDL_GetWindowRelativeMouseMode(target);
}

// Cocoa may defer a grab during a focus click. Check it again after the next event pump.
bool capture(bool enabled) {
    if (!target || (enabled && !focused())) return false;
    if (captured() != enabled && !SDL_SetWindowRelativeMouseMode(target, enabled)) return false;
    frame.delta = {};
    return captured() == enabled;
}

// Only a widget that consumed codepoints this frame needs the OS text service on the next poll.
void textInput(bool enabled) {
    if (!target || SDL_TextInputActive(target) == enabled) return;
    if (!(enabled ? SDL_StartTextInput(target) : SDL_StopTextInput(target)))
        rpc::gpu::displayError("switch text input");
}

// A pad button works like the key or the mouse button its layout names.
void press(int code, bool down, bool repeat) {
    if (code == rpc::gpu::gamepad::click || code == rpc::gpu::gamepad::aim) {
        const auto mask = code == rpc::gpu::gamepad::click ? SDL_BUTTON_LMASK : SDL_BUTTON_RMASK;
        buttons = down ? buttons | mask : buttons & ~mask;
        if (down) frame.clicked |= mask;
        return;
    }
    const int scan = scancode(code);
    if (scan == SDL_SCANCODE_UNKNOWN) return;
    held.set(scan, down);
    if (down) (repeat ? frame.repeated : frame.pressed).set(scan);
}

// Move the pointer for somebody without a mouse. The motion this causes is not a hand on the mouse.
void point(float x, float y) {
    if (!focused() || captured()) return;
    position = {x, y};
    warped = SDL_GetTicks();
    SDL_WarpMouseInWindow(target, x * scaling, y * scaling);
}

void handle(const SDL_Event& event, float scale) {
    switch (event.type) {
    case SDL_EVENT_WINDOW_FOCUS_LOST:
        capture(false);
        release();
        break;
    case SDL_EVENT_WINDOW_FOCUS_GAINED:
        frame.delta = {};
        break;
    case SDL_EVENT_KEY_DOWN:
        rpc::gpu::gamepad::yield();
        if (event.key.repeat) {
            if (held[event.key.scancode]) frame.repeated.set(event.key.scancode);
        } else if (event.key.scancode != SDL_SCANCODE_UNKNOWN) {
            held.set(event.key.scancode);
            frame.pressed.set(event.key.scancode);
        }
        break;
    case SDL_EVENT_KEY_UP:
        held.reset(event.key.scancode);
        break;
    case SDL_EVENT_TEXT_INPUT: {
        if (!SDL_TextInputActive(target)) break;
        const char* text = event.text.text;
        while (const auto code = SDL_StepUTF8(&text, nullptr))
            frame.text.push_back(static_cast<int>(code));
        break;
    }
    case SDL_EVENT_MOUSE_MOTION:
        if (SDL_GetTicks() > warped + 100) rpc::gpu::gamepad::yield();
        position = {event.motion.x / scale, event.motion.y / scale};
        frame.delta.x += event.motion.xrel / scale;
        frame.delta.y += event.motion.yrel / scale;
        break;
    case SDL_EVENT_MOUSE_BUTTON_DOWN:
    case SDL_EVENT_MOUSE_BUTTON_UP: {
        position = {event.button.x / scale, event.button.y / scale};
        if (event.button.button < SDL_BUTTON_LEFT || event.button.button > SDL_BUTTON_X2) break;
        const auto mask = SDL_BUTTON_MASK(event.button.button);
        if (event.type == SDL_EVENT_MOUSE_BUTTON_DOWN) {
            buttons |= mask;
            frame.clicked |= mask;
        } else {
            buttons &= ~mask;
        }
        break;
    }
    case SDL_EVENT_MOUSE_WHEEL: {
        const float sign = event.wheel.direction == SDL_MOUSEWHEEL_FLIPPED ? -1.f : 1.f;
        frame.wheel.x += sign * event.wheel.x;
        frame.wheel.y += sign * event.wheel.y;
        break;
    }
    }
}

int codepoint() {
    frame.reading = true;
    return frame.next < frame.text.size() ? frame.text[frame.next++] : 0;
}
} // namespace

void rpc::gpu::resetInput(SDL_Window* window) {
    if (target) {
        capture(false);
        textInput(false);
    }
    target = window;
    position = {};
    release();
    if (target) gamepad::start();
}

// Lua reads a stable snapshot until the next finish, even for short press/release pairs.
bool rpc::gpu::pollInput(float scale) {
    textInput(frame.reading && focused() && !captured());
    frame = {};
    scaling = scale;
    gamepad::repeat(&press);
    bool closing = false;
    SDL_Event event;
    while (SDL_PollEvent(&event)) {
        if (event.type == SDL_EVENT_QUIT) closing = true;
        gamepad::handle(event, &press);
        if (SDL_GetWindowFromEvent(&event) != target) continue;
        if (event.type == SDL_EVENT_WINDOW_CLOSE_REQUESTED) closing = true;
        handle(event, scale);
    }
    if (captured() && (!focused() || SDL_GetMouseFocus() != target)) capture(false);
    if (SDL_GetMouseFocus() == target) {
        SDL_GetMouseState(&position.x, &position.y);
        position.x /= scale;
        position.y /= scale;
    }
    return closing;
}

void rpc::gpu::bindInput(sol::state& lua) {
    auto key = lua.create_named_table("key");
    for (const auto& entry : special)
        key[entry.name] = entry.code;

    auto input = lua.create_named_table("input");
    input.set_function("down", [](int code) { return held.test(scancode(code)); });
    input.set_function("pressed", [](int code) { return frame.pressed.test(scancode(code)); });
    input.set_function("repeated", [](int code) { return frame.repeated.test(scancode(code)); });
    input.set_function("codepoint", &codepoint);
    input.set_function("mouse", [](int index) { return button(buttons, index); });
    input.set_function("clicked", [](int index) { return button(frame.clicked, index); });
    input.set_function("position", [] { return std::pair{position.x, position.y}; });
    input.set_function("delta", [] { return std::pair{frame.delta.x, frame.delta.y}; });
    input.set_function("wheel", [] {
        return std::abs(frame.wheel.x) > std::abs(frame.wheel.y) ? frame.wheel.x : frame.wheel.y;
    });
    input.set_function("command", [] {
        return held[SDL_SCANCODE_LCTRL] || held[SDL_SCANCODE_RCTRL] || held[SDL_SCANCODE_LGUI] ||
               held[SDL_SCANCODE_RGUI];
    });
    input.set_function("point", &point);
    input.set_function("scroll", [](float amount) { frame.wheel.y += amount; });
    input.set_function("capture", &capture);
    input.set_function("captured", &captured);
    gamepad::bind(lua);
}
