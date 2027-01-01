#include "screen_pass.hpp"
#include "display.hpp"
#include "shader.hpp"

#include <SDL3/SDL_log.h>

#include <algorithm>
#include <stdexcept>
#include <string>

namespace rpc::gpu {
namespace {
template <class T> T checked(T value, const char* operation) {
    if (!value) throw std::runtime_error(std::string(operation) + ": " + SDL_GetError());
    return value;
}

SDL_GPUColorTargetBlendState blending(Blend blend) {
    SDL_GPUColorTargetBlendState state{};
    if (blend == Blend::replace) return state;
    const bool covers = blend != Blend::add;
    state.enable_blend = true;
    state.src_color_blendfactor = state.dst_alpha_blendfactor = SDL_GPU_BLENDFACTOR_ONE;
    if (blend == Blend::mix) state.src_color_blendfactor = SDL_GPU_BLENDFACTOR_SRC_ALPHA;
    state.dst_color_blendfactor = covers ? SDL_GPU_BLENDFACTOR_ONE_MINUS_SRC_ALPHA : SDL_GPU_BLENDFACTOR_ONE;
    state.src_alpha_blendfactor = covers ? SDL_GPU_BLENDFACTOR_ZERO : SDL_GPU_BLENDFACTOR_ONE;
    state.color_blend_op = state.alpha_blend_op = SDL_GPU_BLENDOP_ADD;
    return state;
}
} // namespace

ScreenPass::ScreenPass(const char* fragment, SDL_GPUTextureFormat format, Blend blend) : blend(blend) {
    const ShaderHandle vertex(loadShader("screen.vs")), pixel(loadShader(fragment));
    SDL_GPUColorTargetDescription output{};
    output.format = format;
    output.blend_state = blending(blend);
    SDL_GPUGraphicsPipelineCreateInfo info{};
    info.vertex_shader = vertex.get();
    info.fragment_shader = pixel.get();
    info.primitive_type = SDL_GPU_PRIMITIVETYPE_TRIANGLELIST;
    info.rasterizer_state.enable_depth_clip = true;
    info.multisample_state.sample_count = SDL_GPU_SAMPLECOUNT_1;
    info.target_info.color_target_descriptions = &output;
    info.target_info.num_color_targets = 1;
    pipeline.reset(checked(SDL_CreateGPUGraphicsPipeline(device(), &info), fragment));
}

bool ScreenPass::draw(SDL_GPUTexture* output, std::span<const SDL_GPUTextureSamplerBinding> inputs,
                      std::span<const std::span<const std::byte>> uniforms,
                      std::span<SDL_GPUBuffer* const> buffers) const {
    SDL_GPUColorTargetInfo target{};
    target.texture = output;
    target.load_op = blend == Blend::replace ? SDL_GPU_LOADOP_CLEAR : SDL_GPU_LOADOP_LOAD;
    target.store_op = SDL_GPU_STOREOP_STORE;
    auto* pass = SDL_BeginGPURenderPass(commands(), &target, 1, nullptr);
    if (!pass) {
        SDL_LogWarn(SDL_LOG_CATEGORY_GPU, "Begin screen pass: %s", SDL_GetError());
        return false;
    }
    SDL_BindGPUGraphicsPipeline(pass, pipeline.get());
    SDL_BindGPUFragmentSamplers(pass, 0, inputs.data(), Uint32(inputs.size()));
    if (!buffers.empty()) SDL_BindGPUFragmentStorageBuffers(pass, 0, buffers.data(), Uint32(buffers.size()));
    for (Uint32 slot = 0; const auto bytes : uniforms)
        SDL_PushGPUFragmentUniformData(commands(), slot++, bytes.data(), Uint32(bytes.size()));
    SDL_DrawGPUPrimitives(pass, 3, 1, 0, 0);
    SDL_EndGPURenderPass(pass);
    return true;
}

SamplerHandle clampSampler(SDL_GPUFilter filter) {
    SDL_GPUSamplerCreateInfo info{};
    info.min_filter = info.mag_filter = filter;
    info.address_mode_u = info.address_mode_v = info.address_mode_w = SDL_GPU_SAMPLERADDRESSMODE_CLAMP_TO_EDGE;
    return SamplerHandle(checked(SDL_CreateGPUSampler(device(), &info), "create sampler"));
}

TextureHandle screenTexture(Uint32 width, Uint32 height, SDL_GPUTextureFormat format, Uint32 levels) {
    SDL_GPUTextureCreateInfo info{};
    info.type = SDL_GPU_TEXTURETYPE_2D;
    info.format = format;
    info.usage = SDL_GPU_TEXTUREUSAGE_COLOR_TARGET | SDL_GPU_TEXTUREUSAGE_SAMPLER;
    info.width = width;
    info.height = height;
    info.layer_count_or_depth = 1;
    for (info.num_levels = 1; info.num_levels < levels && std::min(width, height) >> info.num_levels;)
        ++info.num_levels;
    info.sample_count = SDL_GPU_SAMPLECOUNT_1;
    return TextureHandle(checked(SDL_CreateGPUTexture(device(), &info), "create screen texture"));
}
} // namespace rpc::gpu
