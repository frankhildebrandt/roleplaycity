#pragma once

#include <SDL3/SDL_video.h>
#include <SDL3/SDL_gpu.h>
#include <string>

namespace rpc::gpu {
[[noreturn]] void displayError(const char* operation);
void claimWindow(SDL_Window* window);
void releaseTargets();
void beginDrawing();
void submitPasses();
void finishDrawing(bool present);
bool screenshot(const std::string& path);
std::string readPhoto(SDL_GPUTexture* texture, Uint32 side);
} // namespace rpc::gpu
