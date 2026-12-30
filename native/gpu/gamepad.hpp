#pragma once

#include <SDL3/SDL_events.h>
#include <sol/forward.hpp>

namespace rpc::gpu::gamepad {
// A pad button that stands for a key or the mouse passes its Lua code on to the keyboard state.
constexpr int click = -1;
using Press = void (*)(int code, bool down, bool repeat);

void start();
void handle(const SDL_Event& event, Press press);
void repeat(Press press);
void release();
void yield();
void bind(sol::state& lua);
} // namespace rpc::gpu::gamepad
