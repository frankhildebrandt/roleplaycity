#include "tracks.hpp"
#include "pipelines.hpp"
#include "screen_pass.hpp"
#include "shader.hpp"

#include <SDL3/SDL_log.h>

#include <array>
#include <stdexcept>
#include <string>

namespace rpc::gpu {
namespace {
// The output is a factor for the light below. The alpha of collected light stays as it is.
SDL_GPUGraphicsPipeline* createPipeline() {
    const ShaderHandle vertex(loadShader("tracks.vs")), fragment(loadShader("tracks.fs"));
    SDL_GPUColorTargetDescription output{};
    output.format = lightFormat;
    output.blend_state.enable_blend = true;
    output.blend_state.src_color_blendfactor = SDL_GPU_BLENDFACTOR_DST_COLOR;
    output.blend_state.dst_color_blendfactor = SDL_GPU_BLENDFACTOR_ZERO;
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
    if (!pipeline) throw std::runtime_error(std::string("GPU tracks: ") + SDL_GetError());
    return pipeline;
}
} // namespace

Tracks::Tracks() : pipeline(createPipeline()), nearest(clampSampler(SDL_GPU_FILTER_NEAREST)) {}

void Tracks::add(const Mark& mark) {
    marks.add(mark);
    changed = true;
}

// Only a frame with a new step or a rolling wheel uploads anything.
bool Tracks::publish() {
    if (!changed) return bool(buffer);
    if (!buffer) buffer.emplace(Uint32(Marks::limit * sizeof(Mark)));
    const auto bytes = std::as_bytes(marks.all());
    buffer->stage(bytes);
    auto* pass = SDL_BeginGPUCopyPass(commands());
    if (!pass) return false;
    buffer->copy(pass, Uint32(bytes.size()));
    SDL_EndGPUCopyPass(pass);
    changed = false;
    return true;
}

void Tracks::draw(SDL_GPUTexture* light, const Ground& ground) {
    if (!shown || !ground.depth || ground.frame.fogDistance < 0 || !publish()) return;
    SDL_GPUColorTargetInfo target{};
    target.texture = light;
    target.load_op = SDL_GPU_LOADOP_LOAD;
    target.store_op = SDL_GPU_STOREOP_STORE;
    const PassHandle pass(SDL_BeginGPURenderPass(commands(), &target, 1, nullptr));
    if (!pass) {
        SDL_LogWarn(SDL_LOG_CATEGORY_GPU, "Begin track pass: %s", SDL_GetError());
        return;
    }
    auto* entries = buffer->get();
    const SDL_GPUTextureSamplerBinding inputs[]{{ground.depth, nearest.get()}, ground.noise};
    const std::array scale{ground.depthScale.x, ground.depthScale.y, 0.0f, 0.0f};
    SDL_BindGPUGraphicsPipeline(pass.get(), pipeline.get());
    SDL_BindGPUVertexSamplers(pass.get(), 0, &ground.noise, 1);
    SDL_BindGPUVertexStorageBuffers(pass.get(), 0, &entries, 1);
    SDL_BindGPUFragmentSamplers(pass.get(), 0, inputs, Uint32(std::size(inputs)));
    SDL_PushGPUVertexUniformData(commands(), 0, &ground.frame, sizeof(ground.frame));
    SDL_PushGPUFragmentUniformData(commands(), 0, &ground.frame, sizeof(ground.frame));
    SDL_PushGPUFragmentUniformData(commands(), 1, &scale, sizeof(scale));
    SDL_DrawGPUPrimitives(pass.get(), 4, Uint32(marks.all().size()), 0, 0);
}
} // namespace rpc::gpu
