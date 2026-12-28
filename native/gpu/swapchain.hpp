#pragma once

#include <SDL3/SDL_video.h>
#include <string>

namespace rpc::gpu {
[[noreturn]] void displayError(const char* operation);
void claimWindow(SDL_Window* window);
void releaseTargets();
void beginDrawing();
void submitShadows();
void finishDrawing(bool present);
bool screenshot(const std::string& path);
} // namespace rpc::gpu
