#include "samplers.hpp"
#include "mesh.hpp"
#include "swapchain.hpp"

namespace rpc::gpu {
namespace {
SamplerHandle makeSampler(SDL_GPUFilter filter, bool repeat = false, bool shadow = false) {
    SDL_GPUSamplerCreateInfo info{};
    info.mag_filter = info.min_filter = filter;
    info.mipmap_mode = filter == SDL_GPU_FILTER_LINEAR ? SDL_GPU_SAMPLERMIPMAPMODE_LINEAR : SDL_GPU_SAMPLERMIPMAPMODE_NEAREST;
    info.address_mode_u = info.address_mode_v = info.address_mode_w =
        repeat ? SDL_GPU_SAMPLERADDRESSMODE_REPEAT : SDL_GPU_SAMPLERADDRESSMODE_CLAMP_TO_EDGE;
    info.max_lod = 32;
    info.enable_anisotropy = repeat;
    info.max_anisotropy = 4;
    info.enable_compare = shadow;
    info.compare_op = SDL_GPU_COMPAREOP_LESS_OR_EQUAL;
    auto* sampler = SDL_CreateGPUSampler(device(), &info);
    if (!sampler) displayError("create scene sampler");
    return SamplerHandle(sampler);
}
} // namespace

Samplers::Samplers()
    : tiled(makeSampler(SDL_GPU_FILTER_LINEAR, true)), clamp(makeSampler(SDL_GPU_FILTER_LINEAR)),
      raw(makeSampler(SDL_GPU_FILTER_NEAREST)), compare(makeSampler(SDL_GPU_FILTER_LINEAR, false, true)) {
    Color pixel = WHITE;
    white.reset(uploadTexture({&pixel, 1, 1, 1, PIXELFORMAT_UNCOMPRESSED_R8G8B8A8}, false));
    SDL_GPUTextureCreateInfo info{};
    info.type = SDL_GPU_TEXTURETYPE_2D_ARRAY;
    info.format = SDL_GPU_TEXTUREFORMAT_D16_UNORM;
    info.usage = SDL_GPU_TEXTUREUSAGE_SAMPLER | SDL_GPU_TEXTUREUSAGE_DEPTH_STENCIL_TARGET;
    info.width = info.height = info.num_levels = 1;
    info.layer_count_or_depth = cascadeCount;
    empty.reset(SDL_CreateGPUTexture(device(), &info));
    if (!empty) displayError("create shadow placeholder");
}

void Samplers::scene(Materials& materials, Skylight& sky, Shadows& shadows, Targets& targets, Lamps& lamps,
                     bool depth) {
    auto* sun = depth ? empty.get() : shadows.texture();
    auto* mirror = targets.reflection();
    world[0] = person[0] = {white.get(), tiled.get()};
    world[1] = person[1] = {sun, compare.get()};
    world[2] = person[2] = {sun, raw.get()};
    world[3] = person[3] = {materials.noise(), tiled.get()};
    world[4] = {materials.colors(), tiled.get()};
    world[5] = {materials.relief(), tiled.get()};
    world[6] = world[7] = world[8] = {white.get(), clamp.get()};
    world[9] = {mirror ? mirror : white.get(), clamp.get()};
    world[10] = person[4] = {sky.texture(), clamp.get()};
    world[11] = person[5] = {lamps.shadows().texture(), compare.get()};
    person[6] = person[0];
    world[12] = world[13] = {white.get(), tiled.get()};
    grids[0] = lamps.entries();
    grids[1] = lamps.cells();
}

void Samplers::overcast(const std::array<SDL_GPUTexture*, 2>& billows) {
    for (size_t i = 0; i < billows.size(); ++i)
        if (billows[i]) world[6 + i].texture = billows[i];
}

void Samplers::bind(SDL_GPURenderPass* pass, bool skin, bool pictures) {
    if (pictures) world[15] = {portraits ? portraits : world[4].texture, clamp.get()};
    else world[15] = pressed;
    SDL_BindGPUFragmentSamplers(pass, 0, skin ? person : world, skin ? std::size(person) : std::size(world));
    SDL_BindGPUFragmentStorageBuffers(pass, 0, grids, 2);
    current = white.get();
    details = {white.get(), white.get()};
    sheet = nullptr;
}

void Samplers::diffuse(SDL_GPURenderPass* pass, SDL_GPUTexture* texture) {
    if (!texture) texture = white.get();
    if (texture == current) return;
    const SDL_GPUTextureSamplerBinding material{texture, tiled.get()};
    SDL_BindGPUFragmentSamplers(pass, 0, &material, 1);
    current = texture;
}

void Samplers::patterns(SDL_GPURenderPass* pass, SDL_GPUTexture* texture) {
    if (sheet == texture) return;
    const SDL_GPUTextureSamplerBinding atlas{texture, tiled.get()};
    SDL_BindGPUFragmentSamplers(pass, 6, &atlas, 1);
    sheet = texture;
}

// Missing maps are white and keep the factors of the material.
void Samplers::object(SDL_GPURenderPass* pass, const std::array<SDL_GPUTexture*, StaticModel::mapCount>& maps) {
    diffuse(pass, maps[StaticModel::colorMap]);
    const auto orWhite = [this](SDL_GPUTexture* map) { return map ? map : white.get(); };
    const std::array next{orWhite(maps[StaticModel::normalMap]), orWhite(maps[StaticModel::finishMap])};
    if (next == details) return;
    const SDL_GPUTextureSamplerBinding bindings[]{{next[0], tiled.get()}, {next[1], tiled.get()}};
    SDL_BindGPUFragmentSamplers(pass, 12, bindings, 2);
    details = next;
}
} // namespace rpc::gpu
