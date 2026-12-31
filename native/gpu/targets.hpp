#pragma once

#include "gpu/display.hpp"
#include "gpu/pipelines.hpp"
#include <raylib.h>

namespace rpc::gpu {
// What a scene tells about its surfaces besides their light. Motion and colour are missing without their effects.
struct Surfaces {
    SDL_GPUTexture *depth{}, *motion{}, *albedo{};
};

// The main scene is sampled by the lens and has a size of its own. Water samples a second, smaller view.
class Targets {
  public:
    Targets();
    // Record the scene as light or as display values. The mirror image follows with its next frame.
    void collectLight(bool enabled) { formats.color = enabled ? lightFormat : displayFormat; }
    // Also record how far everything moved since the last frame. The mirror image does without.
    void trackMotion(bool enabled) { formats.motion = enabled; }
    void protectSubject(bool enabled) { formats.focus = enabled; }
    // Also record the colour of every surface, so light can bounce to its neighbours.
    void recordAlbedo(bool enabled) { formats.albedo = enabled; }
    Surfaces surfaces() const { return {screen.depth.get(), screen.motion.get(), screen.albedo.get()}; }
    // Draw the next scene into a mirror image of this size. The scene after it can show the image once.
    bool reflect(Extent size);
    // What the current scene knows about the image: -1 while drawing it, 1 for display values, 2 for light.
    float reflected();
    SDL_GPUTexture* reflection() const { return drawing || !valid ? nullptr : mirror.color.get(); }
    // The next begin() writes this format. The mirror image follows its own setting.
    Target format(bool collectsLight) const;
    // Draw to the target of this size. Without one, draw straight to the canvas.
    SDL_GPURenderPass* begin(Vector3 eye, Matrix clip, SDL_GPUTexture* target, Extent size, bool preserve,
                             const Target& written);
    const Target& sceneFormat() const { return formats; }
    // Mirrors and water record light like the scene, but nothing else about their surfaces.
    Target mirrorFormat() const { return {.color = formats.color, .depth = formats.depth}; }
    void finish();

  private:
    struct Pair {
        TextureHandle color, depth, motion, albedo;
        Uint32 w{}, h{};
        SDL_GPUTextureFormat format{}, motionFormat{};
        Uint32 layers{};
    };
    // The canvas or the lens brings the first layer along. Only the mirror image keeps its own.
    void resize(Pair& pair, Uint32 width, Uint32 height, bool withColor, const Target& written);
    Pair screen, direct, mirror;
    Target formats;
    bool drawing{}, valid{}, ready{};
    PassHandle pass;
};
} // namespace rpc::gpu
