#pragma once

#include <SDL3/SDL_video.h>

namespace rpc::gpu {
// The brightest light on the screen below the window as a multiple of white. SDL 3.4 keeps the value of the screen on
// which the window opened, even after the window moved to another one.
float macHeadroom(SDL_Window* window);
} // namespace rpc::gpu
