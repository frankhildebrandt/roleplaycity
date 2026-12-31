#include "gamepad.hpp"

#include <SDL3/SDL.h>
#include <sol/sol.hpp>

#include <algorithm>
#include <array>
#include <cstdint>
#include <string>

namespace {
// The two triggers count as buttons behind the real ones, so a layout can put a key on them.
constexpr int leftTrigger = SDL_GAMEPAD_BUTTON_COUNT, rightTrigger = leftTrigger + 1, buttonCount = rightTrigger + 1;
constexpr Sint16 pulled = 16000, freed = 9000, tilted = 9000;
constexpr Uint64 firstRepeat = 380, nextRepeat = 110;

struct Button {
    int code{};       // what the layout puts on this button
    int sent{};       // what it pressed, until it lets go
    Uint64 again{};
    bool down{}, pressed{};
};

SDL_Gamepad* pad{};
std::array<Button, buttonCount> buttons;
bool inUse{};

int find(const std::string& name) {
    if (name == "lefttrigger") return leftTrigger;
    if (name == "righttrigger") return rightTrigger;
    return SDL_GetGamepadButtonFromString(name.c_str());
}

bool arrow(int index) {
    return index >= SDL_GAMEPAD_BUTTON_DPAD_UP && index <= SDL_GAMEPAD_BUTTON_DPAD_RIGHT;
}

void change(int index, bool down, rpc::gpu::gamepad::Press press) {
    auto& button = buttons[index];
    if (button.down == down) return;
    button.down = down;
    if (down) {
        inUse = button.pressed = true;
        button.sent = button.code;
        button.again = SDL_GetTicks() + firstRepeat;
    }
    if (button.sent) press(button.sent, down, false);
    if (!down) button.sent = 0;
}

void moved(const SDL_GamepadAxisEvent& event, rpc::gpu::gamepad::Press press) {
    const bool trigger = event.axis == SDL_GAMEPAD_AXIS_LEFT_TRIGGER || event.axis == SDL_GAMEPAD_AXIS_RIGHT_TRIGGER;
    if (std::abs(static_cast<int>(event.value)) > tilted) inUse = true;
    if (!trigger) return;
    const int index = event.axis == SDL_GAMEPAD_AXIS_LEFT_TRIGGER ? leftTrigger : rightTrigger;
    change(index, event.value > (buttons[index].down ? freed : pulled), press);
}

void letGo(rpc::gpu::gamepad::Press press) {
    for (int i = 0; i < buttonCount; ++i)
        change(i, false, press);
}

void close() {
    if (pad) SDL_CloseGamepad(pad);
    pad = nullptr;
    inUse = false;
}

// Take the first pad that can be opened, also after another one was unplugged.
void choose() {
    int count = 0;
    SDL_JoystickID* ids = SDL_GetGamepads(&count);
    for (int i = 0; ids && !pad && i < count; ++i)
        pad = SDL_OpenGamepad(ids[i]);
    SDL_free(ids);
}

float axis(const std::string& name) {
    const auto id = SDL_GetGamepadAxisFromString(name.c_str());
    if (!pad || id == SDL_GAMEPAD_AXIS_INVALID) return 0;
    return std::clamp(SDL_GetGamepadAxis(pad, id) / 32767.f, -1.f, 1.f);
}

// Buttons without an entry do nothing. A button that is held keeps its meaning until it is released.
void layout(const sol::table& keys) {
    for (auto& button : buttons)
        button.code = 0;
    for (const auto& [name, code] : keys) {
        const int index = find(name.as<std::string>());
        if (index >= 0 && index < buttonCount) buttons[index].code = code.as<int>();
    }
}

void rumble(float low, float high, int milliseconds) {
    const auto strength = [](float value) { return static_cast<Uint16>(std::clamp(value, 0.f, 1.f) * 65535); };
    if (pad) SDL_RumbleGamepad(pad, strength(low), strength(high), static_cast<Uint32>(std::max(0, milliseconds)));
}
} // namespace

namespace rpc::gpu::gamepad {
// The game runs without a pad, so a system that offers none is no error.
void start() {
    if (!SDL_WasInit(SDL_INIT_GAMEPAD) && !SDL_InitSubSystem(SDL_INIT_GAMEPAD)) return;
    if (!pad) choose();
}

void handle(const SDL_Event& event, Press press) {
    switch (event.type) {
    case SDL_EVENT_GAMEPAD_ADDED:
        if (!pad) choose();
        break;
    case SDL_EVENT_GAMEPAD_REMOVED:
        if (!pad || SDL_GetGamepadID(pad) != event.gdevice.which) break;
        letGo(press);
        close();
        choose();
        break;
    case SDL_EVENT_GAMEPAD_BUTTON_DOWN:
    case SDL_EVENT_GAMEPAD_BUTTON_UP:
        if (pad && SDL_GetGamepadID(pad) == event.gbutton.which && event.gbutton.button < SDL_GAMEPAD_BUTTON_COUNT)
            change(event.gbutton.button, event.gbutton.down, press);
        break;
    case SDL_EVENT_GAMEPAD_AXIS_MOTION:
        if (pad && SDL_GetGamepadID(pad) == event.gaxis.which) moved(event.gaxis, press);
        break;
    }
}

// Start a new frame. The arrows repeat like the keys they stand for.
void repeat(Press press) {
    const auto now = SDL_GetTicks();
    for (int i = 0; i < buttonCount; ++i) {
        auto& button = buttons[i];
        button.pressed = false;
        if (!arrow(i) || !button.down || !button.sent || now < button.again) continue;
        press(button.sent, true, true);
        button.again = now + nextRepeat;
    }
}

// The window lost the focus and with it every held key.
void release() {
    for (auto& button : buttons)
        button.down = button.pressed = false, button.sent = 0;
}

// Somebody reached for the keyboard or the mouse.
void yield() {
    inUse = false;
}

void bind(sol::state& lua) {
    auto table = lua.create_named_table("pad");
    table["click"] = click;
    table["aim"] = aim;
    table.set_function("used", [] { return pad && inUse; });
    table.set_function("axis", &axis);
    table.set_function("pressed", [](const std::string& name) {
        const int index = find(name);
        return index >= 0 && index < buttonCount && buttons[index].pressed;
    });
    table.set_function("layout", &layout);
    table.set_function("rumble", &rumble);
}
} // namespace rpc::gpu::gamepad
