#pragma once

#include "gpu/high_range.hpp"

#include <SDL3/SDL_video.h>
#include <raylib.h>
#include <string>

namespace rpc::gpu {
[[noreturn]] void displayError(const char* operation);
void claimWindow(SDL_Window* window);
void releaseTargets();
void beginDrawing();
void submitPasses();
void finishDrawing(bool present, bool photoPreview);
// What the display can show beyond the canvas.
HighRange& highRange();
// Read the only pixel of a texture with four floats. Waits for the graphics card.
Vector4 readPixel(SDL_GPUTexture* picture);
// Save the ordinary picture. The ending .raw keeps its bytes for tests, .light the half floats for a brighter display.
bool screenshot(const std::string& path);
} // namespace rpc::gpu
