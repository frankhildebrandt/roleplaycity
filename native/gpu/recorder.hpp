#pragma once

#include "gpu/lawn.hpp"
#include "gpu/samplers.hpp"
#include "gpu/skyline.hpp"
#include "gpu/trails.hpp"
#include "graphics/fabric.hpp"
#include "graphics/objects.hpp"
#include "graphics/rig.hpp"

#include <cstddef>

namespace rpc::gpu {
// Encode the GLSL std140 draw blocks directly for both Metal and Vulkan.
class Recorder {
  public:
    Samplers samplers;
    // Pipeline creation can compile driver code. Keep it out of the first frame in a new neighbourhood.
    void warm(std::span<const PipelineStyle> styles) { pipelines.warm(styles); }

    void begin(SDL_GPURenderPass* pass, Target format, Program mode, const Frame& frame);
    void background(Color sky, Color horizon);
    bool shadowPass() const { return mode == Program::depth; }
    bool shading() const { return mode == Program::world; }
    void geometry(const MeshBuffer& mesh, Matrix model, Layer layer = Layer::solid);
    void instances(std::span<const StaticModel::Part> parts, std::span<const Placement> placements,
                   bool fading);
    void glass(const StaticModel::Part& part, std::span<const Placement> placements);
    void pose(Pose& pose, const Matrix& model, Vector4 weights, float wetness, bool owner);
    // A figure whose depth alone matters.
    void pose(const Palette& palette);
    // Look another way within the same pass.
    void look(const Matrix& clip);
    void part(const MeshBuffer& mesh, Matrix transform, SDL_GPUTexture* texture, int kind, Vector4 tint,
              Vector4 detail, bool translucent, SDL_GPUTexture* patterns = nullptr, const Fabric& fabric = {},
              const SkinZones& zones = {}, float lodFade = 0, float backing = 0, bool solidShadow = false);
    // Blades on the ground around the camera, among the scenery and before anything that blends.
    void grass(Lawn& lawn, const Skylight& sky);
    void runoff(const Skylight& sky);
    void halos(const Lamps& lamps, const Skyline& skyline);

  private:
    // The pass also writes how far everything moved since the last frame.
    bool tracks() const { return frame.tracking > 0; }
    void bind(Program shader, bool twoSided = false, bool translucent = false) {
        bind(shader, twoSided ? SDL_GPU_CULLMODE_NONE : SDL_GPU_CULLMODE_BACK, translucent);
    }
    void bind(Program shader, SDL_GPUCullMode cull, bool translucent = false);
    void place(std::span<const Placement> placements);
    void paint(const StaticModel::Part& part);

    struct alignas(16) World {
        float16 model;
        int surface;
        alignas(16) float16 former;
        std::array<Vector4, 128> placements;
    } world{};
    Vector4 blend{};
    float soak{};
    bool cameraOwner{};
    static_assert(offsetof(World, surface) == 64 && offsetof(World, former) == 80 && offsetof(World, placements) == 144);
    static_assert(sizeof(World) == 2192 && sizeof(Frame) == 2208);
    Pipelines pipelines;
    Trails trails;
    Matrix former{};
    SDL_GPURenderPass* pass{};
    SDL_GPUGraphicsPipeline* active{};
    Program mode{};
    Target target;
    Frame frame{};
};
} // namespace rpc::gpu
