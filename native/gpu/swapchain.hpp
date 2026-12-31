#pragma once

#include "gpu/high_range.hpp"

#include <SDL3/SDL_video.h>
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
// Save the ordinary picture. The ending .raw keeps its bytes for tests, .light the half floats for a brighter display.
bool screenshot(const std::string& path);
} // namespace rpc::gpu
