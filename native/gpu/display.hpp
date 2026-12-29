#pragma once

#include <SDL3/SDL_gpu.h>
#include <cstdint>

namespace rpc::gpu {
struct Extent {
    uint32_t w, h;
    bool operator==(const Extent&) const = default;
};

// The game owns one window. Hidden and visible windows render to the same SDR target.
SDL_GPUDevice* device();
SDL_GPUCommandBuffer* commands();
SDL_GPUTexture* canvas(); // R8G8B8A8_UNORM, sample count 1, alpha below 1 marks light beyond white
uint32_t width();         // drawable pixels
uint32_t height();
int logicalWidth();       // Lua and HUD coordinates
int logicalHeight();

// Hooks implemented by the renderer. The device is still valid during shutdown.
void abandonFrame();
void endFrame();
void shutdown();
} // namespace rpc::gpu
