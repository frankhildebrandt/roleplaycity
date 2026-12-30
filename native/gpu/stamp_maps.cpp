#include "stamp_maps.hpp"
#include "pipelines.hpp"
#include "screen_pass.hpp"
#include "shader.hpp"

#include <SDL3/SDL_log.h>

#include <cmath>
#include <stdexcept>
#include <string>

namespace rpc::gpu {
namespace {
SDL_GPUGraphicsPipeline* createPipeline(const char* vertexName, const char* fragmentName) {
    const ShaderHandle vertex(loadShader(vertexName)), fragment(loadShader(fragmentName));
    SDL_GPUColorTargetDescription output{};
    output.format = lightFormat;
    output.blend_state.enable_blend = true;
    output.blend_state.src_color_blendfactor = output.blend_state.dst_color_blendfactor = SDL_GPU_BLENDFACTOR_ONE;
    output.blend_state.src_alpha_blendfactor = output.blend_state.dst_alpha_blendfactor = SDL_GPU_BLENDFACTOR_ONE;
    output.blend_state.color_blend_op = SDL_GPU_BLENDOP_ADD;
    output.blend_state.alpha_blend_op = SDL_GPU_BLENDOP_MAX;
    SDL_GPUGraphicsPipelineCreateInfo info{};
    info.vertex_shader = vertex.get();
    info.fragment_shader = fragment.get();
    info.primitive_type = SDL_GPU_PRIMITIVETYPE_TRIANGLESTRIP;
    info.rasterizer_state.enable_depth_clip = true;
    info.multisample_state.sample_count = SDL_GPU_SAMPLECOUNT_1;
    info.target_info.color_target_descriptions = &output;
    info.target_info.num_color_targets = 1;
    auto* pipeline = SDL_CreateGPUGraphicsPipeline(device(), &info);
    if (!pipeline) throw std::runtime_error(std::string("GPU ") + vertexName + ": " + SDL_GetError());
    return pipeline;
}

TextureHandle createMaps(Uint32 side, Uint32 layers) {
    SDL_GPUTextureCreateInfo info{};
    info.type = SDL_GPU_TEXTURETYPE_2D_ARRAY;
    info.format = lightFormat;
    info.usage = SDL_GPU_TEXTUREUSAGE_COLOR_TARGET | SDL_GPU_TEXTUREUSAGE_SAMPLER;
    info.width = info.height = side;
    info.layer_count_or_depth = layers;
    info.num_levels = 1;
    TextureHandle maps(SDL_CreateGPUTexture(device(), &info));
    if (!maps) throw std::runtime_error(std::string("GPU stamp maps: ") + SDL_GetError());
    return maps;
}

// The corner moves in whole texels, so a stamp keeps its shape while the camera walks.
Vector4 around(Vector3 eye) {
    constexpr float texel = StampMaps::span / StampMaps::side;
    const auto corner = [](float at) { return std::floor((at - 0.5f * StampMaps::span) / texel) * texel; };
    return {corner(eye.x), corner(eye.z), StampMaps::span, 0};
}
} // namespace

StampPass::StampPass(const char* vertex, const char* fragment, Uint32 capacity)
    : pipeline(createPipeline(vertex, fragment)), buffer(capacity) {}

bool StampPass::publish(std::span<const std::byte> stamps) const {
    buffer.stage(stamps);
    auto* pass = SDL_BeginGPUCopyPass(commands());
    if (!pass) return false;
    buffer.copy(pass, Uint32(stamps.size()));
    SDL_EndGPUCopyPass(pass);
    return true;
}

bool StampPass::draw(SDL_GPUTexture* maps, Uint32 layer, Vector4 place, float time, std::span<const std::byte> stamps,
                     Uint32 count) const {
    if (count == 0 || !publish(stamps)) return false;
    SDL_GPUColorTargetInfo target{};
    target.texture = maps;
    target.layer_or_depth_plane = layer;
    target.load_op = SDL_GPU_LOADOP_CLEAR;
    target.store_op = SDL_GPU_STOREOP_STORE;
    const PassHandle pass(SDL_BeginGPURenderPass(commands(), &target, 1, nullptr));
    if (!pass) {
        SDL_LogWarn(SDL_LOG_CATEGORY_GPU, "Begin stamp pass: %s", SDL_GetError());
        return false;
    }
    auto* entries = buffer.get();
    const Vector4 uniforms[]{place, {time, 0, 0, 0}};
    SDL_BindGPUGraphicsPipeline(pass.get(), pipeline.get());
    SDL_BindGPUVertexStorageBuffers(pass.get(), 0, &entries, 1);
    SDL_PushGPUVertexUniformData(commands(), 0, uniforms, sizeof(uniforms));
    SDL_DrawGPUPrimitives(pass.get(), 4, count, 0, 0);
    return true;
}

StampMaps::StampMaps()
    : maps(createMaps(side, count)), trample("trodden.vs", "trodden.fs", Uint32(Stamps<Tread>::limit * sizeof(Tread))),
      ruffle("ripples.vs", "ripples.fs", Uint32(Stamps<Ripple>::limit * sizeof(Ripple))) {}

// Return where the layer lies, see Frame::trodden.
template <class Stamp>
Vector4 StampMaps::paint(const StampPass& pass, Uint32 layer, Stamps<Stamp>& stamps, const Frame& frame) {
    const auto seen = stamps.gather(frame.eye, 0.5f * span, frame.time);
    auto place = around(frame.eye);
    if (!pass.draw(maps.get(), layer, place, frame.time, std::as_bytes(seen), Uint32(seen.size()))) return {};
    place.w = float(layer + 1);
    return place;
}

void StampMaps::draw(Frame& frame, bool grass) {
    latest = latest == trodden ? troddenBefore : trodden;
    frame.trodden[1] = frame.trodden[0];
    frame.trodden[0] = grass ? paint(trample, latest, treads, frame) : Vector4{};
    frame.wakes = paint(ruffle, water, ripples, frame);
}
} // namespace rpc::gpu
