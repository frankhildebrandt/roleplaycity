#include "window_light.hpp"
#include "graphics/geometry.hpp"

#include <span>
#include <stdexcept>
#include <string>

namespace rpc::gpu {
namespace {
// Windows above the layers light nobody. The top layer ends 30 m above the corner of the block.
constexpr float ceiling = 36;
constexpr auto format = SDL_GPU_TEXTUREFORMAT_R16G16B16A16_FLOAT;

SDL_GPUSampler* createSampler() {
    SDL_GPUSamplerCreateInfo info{};
    info.address_mode_u = info.address_mode_v = info.address_mode_w = SDL_GPU_SAMPLERADDRESSMODE_CLAMP_TO_EDGE;
    auto* sampler = SDL_CreateGPUSampler(device(), &info);
    if (!sampler) throw std::runtime_error(std::string("GPU windows: ") + SDL_GetError());
    return sampler;
}
} // namespace

WindowLight::Volumes::Volumes() : planes(format, side) {
    for (auto& volume : light)
        volume = squareTexture(format, SDL_GPU_TEXTUREUSAGE_SAMPLER, side, layers + neonLayers);
}

WindowLight::WindowLight()
    : pipeline(addingPipeline("windows.vs", "windows.fs", format)), neon(format),
      sampler(createSampler()), buffer(Uint32(limit * sizeof(LitWindow))),
      nothing(squareTexture(format, SDL_GPU_TEXTUREUSAGE_SAMPLER, 2, 2)) {}

void WindowLight::show(bool withLamps, bool withDaylight) {
    lamps = withLamps;
    daylight = withDaylight;
    const bool wanted = lamps || daylight;
    if (wanted == volumes.has_value()) return;
    volumes.reset();
    if (wanted) volumes.emplace();
}

void WindowLight::gather(const DrawList& scenery, Vector3 origin, const Lamps& known) {
    windows.clear();
    neon.clear();
    if (!volumes) return;
    if (lamps) neon.gather(scenery, origin, known);
    scenery.meshes([&](const SceneryMesh& mesh, const Matrix& model) {
        for (const auto& window : mesh.windows)
            if (window.clear() ? daylight : lamps) windows.push_back(window.placed(model, origin));
    });
    const auto unreachable = [](const LitWindow& window) { return window.center.y > ceiling; };
    std::erase_if(windows, unreachable);
    if (windows.size() > limit) windows.resize(limit);
}

void WindowLight::bake(int target, int slice, SDL_GPUTexture* fromAbove) {
    if (!volumes) return;
    if (slice == 0) {
        buffer.fill(std::as_bytes(std::span(windows)));
        neon.upload();
    }
    auto* volume = volumes->light[target].get();
    if (slice < layers) bake(volume, slice, [&](SDL_GPURenderPass* pass) { draw(pass, slice, fromAbove); });
    if (const int own = slice - firstNeon; own >= 0)
        bake(volume, layers + own, [&](SDL_GPURenderPass* pass) { neon.draw(pass, own); });
    if (slice + SlicePlanes::count < SkylightGrid::height) return;
    volumes->filled[target] = true;
    volumes->neon[target] = !neon.empty();
}

template <class Draw> void WindowLight::bake(SDL_GPUTexture* volume, int layer, Draw draw) {
    PassHandle pass(volumes->planes.begin(commands(), {}));
    draw(pass.get());
    pass.reset();
    volumes->planes.store(commands(), volume, layer);
}

void WindowLight::draw(SDL_GPURenderPass* pass, int slice, SDL_GPUTexture* fromAbove) const {
    if (windows.empty()) return;
    const Vector4 draw{float(slice), 0, 0, 0};
    auto* storage = buffer.get();
    const SDL_GPUTextureSamplerBinding heights{fromAbove, sampler.get()};
    SDL_BindGPUGraphicsPipeline(pass, pipeline.get());
    SDL_BindGPUVertexStorageBuffers(pass, 0, &storage, 1);
    SDL_BindGPUVertexSamplers(pass, 0, &heights, 1);
    SDL_PushGPUVertexUniformData(commands(), 0, &draw, sizeof(draw));
    SDL_PushGPUFragmentUniformData(commands(), 0, &draw, sizeof(draw));
    SDL_DrawGPUPrimitives(pass, 4, Uint32(windows.size()), 0, 0);
}
} // namespace rpc::gpu
