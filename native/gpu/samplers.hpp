#pragma once

#include "gpu/materials.hpp"
#include "gpu/skylight.hpp"
#include "gpu/shadows.hpp"
#include "gpu/targets.hpp"
#include "graphics/lamps.hpp"
#include "graphics/objects.hpp"

#include <span>

namespace rpc::gpu {
// All shaders use the same scene inputs. Never sample an attachment while replacing it.
class Samplers {
  public:
    Samplers();
    void scene(Materials& materials, Skylight& sky, Shadows& shadows, Targets& targets, Lamps& lamps,
               bool depth);
    // Show this picture of the last frame in smooth surfaces until the next scene().
    void recall(SDL_GPUTexture* echo) { world[8].texture = echo; }
    // Sun shadow with and without comparison, noise and visible sky, in the order of shadows.glsl and surroundings.glsl.
    std::span<const SDL_GPUTextureSamplerBinding> daylight() const { return std::span(person).subspan(1, 4); }
    // Show these two pictures of clouds until the next scene(). Without pictures the shaders do not look them up.
    void overcast(const std::array<SDL_GPUTexture*, 2>& billows);
    // The light that windows throw around them. Bind it for every pass, as all shaders of the scene name it.
    void shine(SDL_GPUTexture* windows) { world[14] = person[7] = {windows, clamp.get()}; }
    // What presses on the ground around the camera, see StampMaps. It stays until the next call.
    void ground(SDL_GPUTexture* stamps) { pressed = {stamps, clamp.get()}; }
    const SDL_GPUTextureSamplerBinding& ground() const { return pressed; }
    // Single texels of a map without filtering.
    SDL_GPUTextureSamplerBinding texels(SDL_GPUTexture* map) const { return {map, raw.get()}; }
    const SDL_GPUTextureSamplerBinding& noise() const { return world[3]; }
    // The pictures of distant trees stay until the next call.
    void portray(SDL_GPUTexture* pictures) { portraits = pictures; }
    // Cards of distant trees and tiles that change their detail read the pictures where all other scenery reads the ground.
    void bind(SDL_GPURenderPass* pass, bool skin, bool pictures);
    void diffuse(SDL_GPURenderPass* pass, SDL_GPUTexture* texture);
    void patterns(SDL_GPURenderPass* pass, SDL_GPUTexture* texture);
    void object(SDL_GPURenderPass* pass, const std::array<SDL_GPUTexture*, StaticModel::mapCount>& maps);

  private:
    SamplerHandle tiled, clamp, raw, compare;
    TextureHandle white, empty;
    SDL_GPUTextureSamplerBinding world[16]{}, person[8]{};
    SDL_GPUTextureSamplerBinding pressed{};
    SDL_GPUBuffer* grids[2]{};
    SDL_GPUTexture* current{};
    SDL_GPUTexture* sheet{};
    SDL_GPUTexture* portraits{};
    std::array<SDL_GPUTexture*, 2> details{}; // normal and finish map of the current object
};
} // namespace rpc::gpu
