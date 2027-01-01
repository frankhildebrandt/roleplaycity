#include "neon_light.hpp"
#include "graphics/geometry.hpp"
#include "gpu/slice_planes.hpp"

namespace rpc::gpu {
namespace {
// Heights above the corner of the block that the volume covers, with the reach of a light on both sides.
constexpr float lowest = 4.5f - Neon::farthest, highest = 22.5f + Neon::farthest;
} // namespace

NeonLight::NeonLight(SDL_GPUTextureFormat format)
    : pipeline(addingPipeline("neon.vs", "neon.fs", format)), buffer(Uint32(limit * sizeof(Neon))) {}

std::vector<Neon>& NeonLight::letters() {
    static std::vector<Neon> letters;
    return letters;
}

void NeonLight::gather(const DrawList& scenery, Vector3 origin, const Lamps& lamps) {
    neons = letters();
    for (auto& neon : neons) neon.center -= origin;
    scenery.meshes([&](const SceneryMesh& mesh, const Matrix& model) {
        if (!mesh.neons.valid()) return;
        for (const auto& neon : mesh.neons.get()) neons.push_back(neon.placed(model));
    });
    std::erase_if(neons, [](const Neon& neon) { return neon.center.y < lowest || neon.center.y > highest; });
    if (neons.size() > limit) neons.erase(neons.begin() + limit, neons.end());
    for (auto& neon : neons) neon.light *= 1 - lamps.stands(neon.center + origin, neon.light);
}

void NeonLight::draw(SDL_GPURenderPass* pass, int slice) const {
    if (neons.empty()) return;
    const Vector4 draw{float(slice), 0, 0, 0};
    auto* storage = buffer.get();
    SDL_BindGPUGraphicsPipeline(pass, pipeline.get());
    SDL_BindGPUVertexStorageBuffers(pass, 0, &storage, 1);
    SDL_PushGPUVertexUniformData(commands(), 0, &draw, sizeof(draw));
    SDL_PushGPUFragmentUniformData(commands(), 0, &draw, sizeof(draw));
    SDL_DrawGPUPrimitives(pass, 4, Uint32(neons.size()), 0, 0);
}
} // namespace rpc::gpu
