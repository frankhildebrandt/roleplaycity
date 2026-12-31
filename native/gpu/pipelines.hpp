#pragma once

#include "gpu/handle.hpp"

#include <compare>
#include <map>
#include <string_view>

namespace rpc::gpu {
enum class Program {
    background, world, lacquer, ground, canopy, card, windows, water, sky, object, grass, transition, weather, runoff, pane,
    depth, cover, person, skin, hair, strands, garment, fabric, rigid, rigidDepth, personDepth, solidSkinDepth, glow
};

// A scene holds either display values or, for the film, linear light far beyond white.
inline constexpr auto displayFormat = SDL_GPU_TEXTUREFORMAT_R8G8B8A8_UNORM;
inline constexpr auto lightFormat = SDL_GPU_TEXTUREFORMAT_R16G16B16A16_FLOAT;

inline constexpr auto albedoFormat = SDL_GPU_TEXTUREFORMAT_R8G8B8A8_UNORM;

struct Target {
    SDL_GPUTextureFormat color = displayFormat;
    SDL_GPUTextureFormat depth = SDL_GPU_TEXTUREFORMAT_D32_FLOAT;
    SDL_GPUSampleCount samples = SDL_GPU_SAMPLECOUNT_1;
    bool clamp = false;
    bool motion = false; // a second target takes how far every surface moved
    bool albedo = false; // a third one takes the colour of every surface without its light

    bool focus = false;  // the camera owner's visible pixels share the motion attachment

    SDL_GPUTextureFormat motionFormat() const {
        if (!motion) return SDL_GPU_TEXTUREFORMAT_R8_UNORM;
        return focus ? SDL_GPU_TEXTUREFORMAT_R16G16B16A16_FLOAT : SDL_GPU_TEXTUREFORMAT_R16G16_FLOAT;
    }

    // The third target needs the second one in between.
    Uint32 layers() const { return albedo ? 3 : motion || focus ? 2 : 1; }
    auto operator<=>(const Target&) const = default;
};

// The parts of a figure. The most common ones have a program of their own, see shaders/surface.glsl.
constexpr bool isFigure(Program program) { return program >= Program::person && program <= Program::fabric; }

// Keep one cache per renderer. Destroy it before releasing the display device.
class Pipelines {
  public:
    Pipelines() = default;
    Pipelines(const Pipelines&) = delete;
    Pipelines& operator=(const Pipelines&) = delete;

    // Shadows have no color target. Both personDepth and rigidDepth keep the person fragment bindings.
    // Rigid attachments use a world mesh and surface zero in both person stages.
    SDL_GPUGraphicsPipeline* get(Program program, const Target& target, bool doubleSided = false,
                                 bool translucent = false) {
        return get(program, target, doubleSided ? SDL_GPU_CULLMODE_NONE : SDL_GPU_CULLMODE_BACK, translucent);
    }
    SDL_GPUGraphicsPipeline* get(Program program, const Target& target, SDL_GPUCullMode cull, bool translucent = false);

  private:
    struct Key {
        Program program;
        Target target;
        SDL_GPUCullMode cull;
        bool translucent;
        auto operator<=>(const Key&) const = default;
    };

    SDL_GPUShader* shader(const char* name);
    std::map<std::string_view, ShaderHandle> shaders;
    std::map<Key, PipelineHandle> pipelines;
};
} // namespace rpc::gpu
