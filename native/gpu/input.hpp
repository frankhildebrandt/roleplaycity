#pragma once

#include <SDL3/SDL_video.h>
#include <sol/forward.hpp>

namespace rpc::gpu {
void bindInput(sol::state& lua);
void resetInput(SDL_Window* window);
bool pollInput(float scale);
} // namespace rpc::gpu
