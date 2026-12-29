#pragma once

#include "gpu/display.hpp"
#include "gpu/pipelines.hpp"
#include <raylib.h>

namespace rpc::gpu {
// The main scene is sampled by the lens and has a size of its own. Water samples a second, smaller view.
class Targets {
  public:
    Targets();
    // Record the scene as light or as display values. The mirror image follows with its next frame.
    void collectLight(bool enabled) { formats.color = enabled ? lightFormat : displayFormat; }
    // Also record how far everything moved since the last frame. The mirror image does without.
    void trackMotion(bool enabled) { formats.motion = enabled; }
    SDL_GPUTexture* motion() const { return screen.motion.get(); }
    bool reflect(float elevation, Uint32 maxWidth);
    Vector2 reflectionPlane();
    SDL_GPUTexture* reflection() const { return drawing || !valid ? nullptr : mirror.color.get(); }
    SDL_GPUTexture* depth() const { return screen.depth.get(); }
    // The next begin() writes this format. The mirror image follows its own setting.
    Target format(bool collectsLight) const;
    // Draw to the target of this size. Without one, draw straight to the canvas.
    SDL_GPURenderPass* begin(Vector3 eye, Matrix clip, SDL_GPUTexture* target, Extent size, bool preserve,
                             const Target& written);
    const Target& sceneFormat() const { return formats; }
    void finish();

  private:
    struct Pair {
        TextureHandle color, depth, motion;
        Uint32 w{}, h{};
        SDL_GPUTextureFormat format{};
    };
    void resize(Pair& pair, Uint32 width, Uint32 height, bool withColor, bool withMotion);
    Pair screen, direct, mirror;
    Target formats;
    float height{};
    bool drawing{}, valid{}, ready{};
    PassHandle pass;
};
} // namespace rpc::gpu
