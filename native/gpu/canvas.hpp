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
// On a scene that collects light, shine makes the ink of a lit sign that many times as bright.
void paint(std::span<const Ink> triangles, Atlas atlas, bool world, bool depth, float shine = 1);
void scissor(int x, int y, int width, int height);
void unclip();
// Apply the current logical HUD clip to a studio pass on the same display target.
void clipStudio(SDL_GPURenderPass* pass);
void clear(Color color);
Vector3 eye();
void stroke(Vector3 a, Vector3 b, Color color, bool depth);

// Borrow the scene's color and depth targets after its geometry pass. A null color selects the HUD.
// Ink on a scene that collects light is converted, so it looks the same once the film is developed.
// Scene ink uses the same eye-relative reversed depth as the geometry below it.
void sceneInk(Vector3 eye, Matrix clip, SDL_GPUTexture* color, SDL_GPUTexture* depth,
              SDL_GPUSampleCount samples, SDL_GPUTexture* resolve = nullptr,
              SDL_GPUTextureFormat depthFormat = SDL_GPU_TEXTUREFORMAT_D32_FLOAT,
              SDL_GPUTextureFormat colorFormat = SDL_GPU_TEXTUREFORMAT_R8G8B8A8_UNORM);
// Record pending draws and any requested MSAA resolve into the display's current command buffer.
void flushInk();
void prepareInk(SDL_GPUTextureFormat depthFormat, SDL_GPUTextureFormat colorFormat);
// Release canvas resources while the display device is still valid. Later font destruction is safe.
void shutdownInk();
} // namespace rpc::gpu
