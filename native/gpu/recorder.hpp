#pragma once

#include "gpu/samplers.hpp"
#include "graphics/objects.hpp"
#include "graphics/rig.hpp"

#include <cstddef>

namespace rpc::gpu {
// Encode the GLSL std140 draw blocks directly for both Metal and Vulkan.
class Recorder {
  public:
    Samplers samplers;
    void warmScene(const Target& color);
    void warmDepth(SDL_GPUTextureFormat sun, SDL_GPUTextureFormat cover);

    void begin(SDL_GPURenderPass* pass, Target format, Program mode, const Frame& frame);
    void background(Color sky, Color horizon);
    bool shading() const { return mode == Program::world; }
    void geometry(const MeshBuffer& mesh, Matrix model, bool rain = false, bool leaves = false);
    void instances(const std::vector<StaticModel::Part>& parts, std::span<const Placement> placements, bool fading);
    void pose(Pose& pose, Vector4 weights, float wetness);
    void part(const MeshBuffer& mesh, Matrix transform, SDL_GPUTexture* texture, int kind, Vector4 tint,
              Vector4 detail, bool translucent, SDL_GPUTexture* patterns = nullptr);
    void halos(Lamps& lamps);

  private:
    void bind(Program shader, bool twoSided = false, bool translucent = false);
    void paint(const StaticModel::Part& part);

    struct alignas(16) World {
        float16 model;
        int surface;
        alignas(16) std::array<Vector4, 128> placements;
    } world{};
    Vector4 blend{};
    float soak{};
    static_assert(offsetof(World, surface) == 64 && offsetof(World, placements) == 80);
    static_assert(sizeof(World) == 2128 && sizeof(Frame) == 1456);
    Pipelines pipelines;
    SDL_GPURenderPass* pass{};
    SDL_GPUGraphicsPipeline* active{};
    Program mode{};
    Target target;
    Frame frame{};
};
} // namespace rpc::gpu
