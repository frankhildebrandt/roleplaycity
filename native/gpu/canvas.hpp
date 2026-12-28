#pragma once

#include <SDL3/SDL_gpu.h>
#include <raylib.h>
#include <cstdint>
#include <span>

namespace rpc::gpu {
// Overlay vertices use logical pixels unless the batch is in the 3D world.
// Positions in a world batch are relative to the camera eye, in metres.
struct Ink {
    Vector3 position;
    Vector2 uv;
    Color color;
};

using Atlas = uint32_t;
Atlas makeAtlas(int width, int height, const unsigned char* rgba);
void freeAtlas(Atlas atlas);
void paint(std::span<const Ink> triangles, Atlas atlas, bool world, bool depth);
void scissor(int x, int y, int width, int height);
void unclip();
// Apply the current logical HUD clip to a studio pass on the same display target.
void clipStudio(SDL_GPURenderPass* pass);
void clear(Color color);
Vector3 eye();
void stroke(Vector3 a, Vector3 b, Color color, bool depth);

// Borrow the scene's RGBA8 and depth targets after its geometry pass. A null color selects the HUD.
// The clip matrix projects eye-relative positions with a [-w, w] depth range. Resolve only MSAA targets.
void sceneInk(Vector3 eye, Matrix clip, SDL_GPUTexture* color, SDL_GPUTexture* depth,
              SDL_GPUSampleCount samples, SDL_GPUTexture* resolve = nullptr,
              SDL_GPUTextureFormat depthFormat = SDL_GPU_TEXTUREFORMAT_D32_FLOAT);
// Record pending draws and any requested MSAA resolve into the display's current command buffer.
void flushInk();
void prepareInk(SDL_GPUTextureFormat depthFormat);
// Release canvas resources while the display device is still valid. Later font destruction is safe.
void shutdownInk();
} // namespace rpc::gpu
