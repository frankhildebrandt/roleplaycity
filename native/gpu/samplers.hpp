#pragma once

#include "gpu/materials.hpp"
#include "gpu/skylight.hpp"
#include "gpu/shadows.hpp"
#include "gpu/targets.hpp"
#include "graphics/lamps.hpp"
#include "graphics/objects.hpp"

namespace rpc::gpu {
// All shaders use the same scene inputs. Never sample an attachment while replacing it.
class Samplers {
  public:
    Samplers();
    void scene(Materials& materials, Skylight& sky, Shadows& shadows, Targets& targets, Lamps& lamps,
               bool depth);
    void bind(SDL_GPURenderPass* pass, bool skin);
    void diffuse(SDL_GPURenderPass* pass, SDL_GPUTexture* texture);
    void patterns(SDL_GPURenderPass* pass, SDL_GPUTexture* texture);
    void object(SDL_GPURenderPass* pass, const std::array<SDL_GPUTexture*, StaticModel::mapCount>& maps);

  private:
    SamplerHandle tiled, clamp, raw, compare;
    TextureHandle white, empty;
    SDL_GPUTextureSamplerBinding world[11]{}, person[6]{};
    SDL_GPUBuffer* grids[2]{};
    SDL_GPUTexture* current{};
    SDL_GPUTexture* sheet{};
    std::array<SDL_GPUTexture*, 2> details{}; // normal and finish map of the current object
};
} // namespace rpc::gpu
