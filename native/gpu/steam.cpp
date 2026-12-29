#include "steam.hpp"
#include "pipelines.hpp"
#include "screen_pass.hpp"
#include "shader.hpp"
#include "graphics/strongest.hpp"

#include <SDL3/SDL_log.h>

#include <algorithm>
#include <stdexcept>
#include <string>

namespace rpc::gpu {
namespace {
// Must match the number in shaders/steam.vs.
constexpr Uint32 puffsPerPlume = 24;

// A source reaches its full power within about a second.
constexpr float pace = 0.01f;

// The alpha of collected light holds the share that came from the surroundings. Steam keeps it.
SDL_GPUGraphicsPipeline* createPipeline(const char* name) {
    const ShaderHandle vertex(loadShader(name)), fragment(loadShader("steam.fs"));
    SDL_GPUColorTargetDescription output{};
    output.format = lightFormat;
    output.blend_state.enable_blend = true;
    output.blend_state.src_color_blendfactor = SDL_GPU_BLENDFACTOR_ONE;
    output.blend_state.dst_color_blendfactor = SDL_GPU_BLENDFACTOR_ONE_MINUS_SRC_ALPHA;
    output.blend_state.src_alpha_blendfactor = SDL_GPU_BLENDFACTOR_ZERO;
    output.blend_state.dst_alpha_blendfactor = SDL_GPU_BLENDFACTOR_ONE;
    output.blend_state.color_blend_op = output.blend_state.alpha_blend_op = SDL_GPU_BLENDOP_ADD;
    SDL_GPUGraphicsPipelineCreateInfo info{};
    info.vertex_shader = vertex.get();
    info.fragment_shader = fragment.get();
    info.primitive_type = SDL_GPU_PRIMITIVETYPE_TRIANGLESTRIP;
    info.rasterizer_state.enable_depth_clip = true;
    info.multisample_state.sample_count = SDL_GPU_SAMPLECOUNT_1;
    info.target_info.color_target_descriptions = &output;
    info.target_info.num_color_targets = 1;
    auto* pipeline = SDL_CreateGPUGraphicsPipeline(device(), &info);
    if (!pipeline) throw std::runtime_error(std::string("GPU steam: ") + SDL_GetError());
    return pipeline;
}
} // namespace

Steam::Steam()
    : plumePipeline(createPipeline("steam.vs")), puffPipeline(createPipeline("puffs.vs")),
      nearest(clampSampler(SDL_GPU_FILTER_NEAREST)), buffer(Uint32(Puffs::limit * sizeof(Puff))) {}

int Steam::select(Vector3 eye, std::array<Plume, limit>& selected) const {
    const auto far = [&](const Plume& plume) { return Vector3Distance(plume.position, eye); };
    const auto ranked = strongest(plumes, limit, [&](const Plume& plume) {
        return plume.power * plume.size / (1 + far(plume));
    });
    const auto end = std::ranges::transform(ranked, selected.begin(), [](const auto& entry) {
        auto plume = entry.second;
        plume.power *= entry.first;
        return plume;
    }).out;
    std::sort(selected.begin(), end, [&](const Plume& a, const Plume& b) { return far(a) > far(b); });
    return int(ranked.size());
}

// Return how many puffs there are to draw.
Uint32 Steam::publishPuffs(const Frame& frame) {
    const auto visible = puffs.visible(frame.eye, frame.time);
    if (visible.empty()) return 0;
    const auto bytes = std::as_bytes(visible);
    buffer.stage(bytes);
    auto* pass = SDL_BeginGPUCopyPass(commands());
    if (!pass) return 0;
    buffer.copy(pass, Uint32(bytes.size()));
    SDL_EndGPUCopyPass(pass);
    return Uint32(visible.size());
}

void Steam::draw(SDL_GPUTexture* light, const Haze& haze) {
    approach(plumes, wanted, pace);
    const bool submerged = haze.frame.fogDistance < 0;
    if (!shown || submerged || !haze.depth) return;
    const auto drifting = publishPuffs(haze.frame);
    Draw draw{haze.lamps.count(), {}};
    const auto rising = Uint32(select(haze.frame.eye, draw.plumes)) * puffsPerPlume;
    if (rising + drifting == 0) return;

    SDL_GPUColorTargetInfo target{};
    target.texture = light;
    target.load_op = SDL_GPU_LOADOP_LOAD;
    target.store_op = SDL_GPU_STOREOP_STORE;
    const PassHandle pass(SDL_BeginGPURenderPass(commands(), &target, 1, nullptr));
    if (!pass) {
        SDL_LogWarn(SDL_LOG_CATEGORY_GPU, "Begin steam pass: %s", SDL_GetError());
        return;
    }
    const std::array storage{haze.lamps.entries(), buffer.get()};
    const SDL_GPUTextureSamplerBinding inputs[]{{haze.depth, nearest.get()}, haze.daylight[2]};
    const std::array scale{haze.depthScale.x, haze.depthScale.y, 0.0f, 0.0f};
    SDL_PushGPUVertexUniformData(commands(), 0, &haze.frame, sizeof(haze.frame));
    SDL_PushGPUVertexUniformData(commands(), 1, &draw, sizeof(draw));
    SDL_PushGPUFragmentUniformData(commands(), 0, &scale, sizeof(scale));
    const auto paint = [&](const PipelineHandle& pipeline, Uint32 buffers, Uint32 count) {
        if (count == 0) return;
        SDL_BindGPUGraphicsPipeline(pass.get(), pipeline.get());
        SDL_BindGPUVertexSamplers(pass.get(), 0, haze.daylight.data(), Uint32(haze.daylight.size()));
        SDL_BindGPUVertexStorageBuffers(pass.get(), 0, storage.data(), buffers);
        SDL_BindGPUFragmentSamplers(pass.get(), 0, inputs, Uint32(std::size(inputs)));
        SDL_DrawGPUPrimitives(pass.get(), 4, count, 0, 0);
    };
    paint(plumePipeline, 1, rising);
    paint(puffPipeline, 2, drifting);
}
} // namespace rpc::gpu
