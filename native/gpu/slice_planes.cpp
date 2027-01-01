#include "slice_planes.hpp"
#include "shader.hpp"

#include <stdexcept>
#include <string>

namespace rpc::gpu {
namespace {
template <class T> T checked(T value, const char* operation) {
    if (!value) throw std::runtime_error(std::string("GPU volume: ") + operation + ": " + SDL_GetError());
    return value;
}
} // namespace

TextureHandle squareTexture(SDL_GPUTextureFormat format, SDL_GPUTextureUsageFlags usage, Uint32 side,
                            Uint32 slices) {
    SDL_GPUTextureCreateInfo info{};
    info.type = slices == 1 ? SDL_GPU_TEXTURETYPE_2D : SDL_GPU_TEXTURETYPE_3D;
    info.format = format;
    info.usage = usage;
    info.width = info.height = side;
    info.layer_count_or_depth = slices;
    info.num_levels = 1;
    info.sample_count = SDL_GPU_SAMPLECOUNT_1;
    return TextureHandle(checked(SDL_CreateGPUTexture(device(), &info), "create texture"));
}

PipelineHandle addingPipeline(const char* vertexName, const char* fragmentName, SDL_GPUTextureFormat format) {
    const ShaderHandle vertex(loadShader(vertexName)), fragment(loadShader(fragmentName));
    SDL_GPUColorTargetDescription outputs[SlicePlanes::count]{};
    for (auto& output : outputs) {
        output.format = format;
        auto& blend = output.blend_state;
        blend.enable_blend = true;
        blend.src_color_blendfactor = blend.dst_color_blendfactor = SDL_GPU_BLENDFACTOR_ONE;
        blend.src_alpha_blendfactor = blend.dst_alpha_blendfactor = SDL_GPU_BLENDFACTOR_ONE;
        blend.color_blend_op = blend.alpha_blend_op = SDL_GPU_BLENDOP_ADD;
    }
    SDL_GPUGraphicsPipelineCreateInfo info{};
    info.vertex_shader = vertex.get();
    info.fragment_shader = fragment.get();
    info.primitive_type = SDL_GPU_PRIMITIVETYPE_TRIANGLESTRIP;
    info.rasterizer_state.enable_depth_clip = true;
    info.multisample_state.sample_count = SDL_GPU_SAMPLECOUNT_1;
    info.target_info.color_target_descriptions = outputs;
    info.target_info.num_color_targets = SlicePlanes::count;
    return PipelineHandle(checked(SDL_CreateGPUGraphicsPipeline(device(), &info), fragmentName));
}

SlicePlanes::SlicePlanes(SDL_GPUTextureFormat format, Uint32 side) : side(side) {
    for (auto& plane : planes)
        plane = squareTexture(format, SDL_GPU_TEXTUREUSAGE_COLOR_TARGET, side);
}

SDL_GPURenderPass* SlicePlanes::begin(SDL_GPUCommandBuffer* command, SDL_FColor empty) const {
    SDL_GPUColorTargetInfo targets[count]{};
    for (int i = 0; i < count; ++i) {
        auto& target = targets[i];
        target.texture = planes[i].get();
        target.clear_color = empty;
        target.load_op = SDL_GPU_LOADOP_CLEAR;
        target.store_op = SDL_GPU_STOREOP_STORE;
        target.cycle = true;
    }
    return checked(SDL_BeginGPURenderPass(command, targets, count, nullptr), "begin slice pass");
}

void SlicePlanes::store(SDL_GPUCommandBuffer* command, SDL_GPUTexture* volume, int first) const {
    auto* pass = checked(SDL_BeginGPUCopyPass(command), "copy slices");
    for (int i = 0; i < count; ++i) {
        SDL_GPUTextureLocation from{}, to{};
        from.texture = planes[i].get();
        to.texture = volume;
        to.z = static_cast<Uint32>(first + i);
        SDL_CopyGPUTextureToTexture(pass, &from, &to, side, side, 1, to.z == 0);
    }
    SDL_EndGPUCopyPass(pass);
}
} // namespace rpc::gpu
