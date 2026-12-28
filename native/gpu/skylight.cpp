#include "skylight.hpp"
#include "display.hpp"
#include "shader.hpp"

#include <memory>
#include <stdexcept>
#include <string>
#include <utility>

namespace rpc::gpu {
namespace {
constexpr auto volumeFormat = SDL_GPU_TEXTUREFORMAT_R8G8B8A8_UNORM;
constexpr auto colorUsage = SDL_GPU_TEXTUREUSAGE_COLOR_TARGET | SDL_GPU_TEXTUREUSAGE_SAMPLER;

template <class T> T checked(T value, const char* operation) {
    if (!value) throw std::runtime_error(std::string("GPU skylight: ") + operation + ": " + SDL_GetError());
    return value;
}

PipelineHandle makePipeline() {
    const ShaderHandle vertex(loadShader("screen.vs")), fragment(loadShader("skylight.fs"));
    SDL_GPUColorTargetDescription target{};
    target.format = volumeFormat;
    SDL_GPUGraphicsPipelineCreateInfo info{};
    info.vertex_shader = vertex.get();
    info.fragment_shader = fragment.get();
    info.primitive_type = SDL_GPU_PRIMITIVETYPE_TRIANGLELIST;
    info.rasterizer_state.enable_depth_clip = true;
    info.multisample_state.sample_count = SDL_GPU_SAMPLECOUNT_1;
    info.target_info.color_target_descriptions = &target;
    info.target_info.num_color_targets = 1;
    return PipelineHandle(checked(SDL_CreateGPUGraphicsPipeline(device(), &info), "create slice pipeline"));
}

SamplerHandle makeSampler() {
    SDL_GPUSamplerCreateInfo info{};
    info.min_filter = info.mag_filter = SDL_GPU_FILTER_LINEAR;
    info.address_mode_u = info.address_mode_v = info.address_mode_w =
        SDL_GPU_SAMPLERADDRESSMODE_CLAMP_TO_EDGE;
    return SamplerHandle(checked(SDL_CreateGPUSampler(device(), &info), "create cover sampler"));
}

TextureHandle makeTexture(SDL_GPUTextureFormat format, SDL_GPUTextureUsageFlags usage, Uint32 side,
                          Uint32 slices = 1) {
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

// A restart can overtake an unfinished bake. Only slice zero may discard all earlier planes.
SDL_GPURenderPass* slicePass(SDL_GPUCommandBuffer* command, SDL_GPUTexture* volume, int slice,
                             SDL_GPULoadOp load) {
    SDL_GPUColorTargetInfo target{};
    target.texture = volume;
    target.layer_or_depth_plane = static_cast<Uint32>(slice);
    target.clear_color = {1, 0, 0, 1};
    target.load_op = load;
    target.store_op = SDL_GPU_STOREOP_STORE;
    target.cycle = slice == 0;
    return checked(SDL_BeginGPURenderPass(command, &target, 1, nullptr), "begin slice pass");
}
} // namespace

// Before the first bake the sampled volume represents unobstructed sky, even outside a frame.
Skylight::Skylight()
    : pipeline(makePipeline()), sampler(makeSampler()),
      cover(makeTexture(SDL_GPU_TEXTUREFORMAT_R16G16_FLOAT, colorUsage, SkylightGrid::texels)),
      depth(makeTexture(depthFormat(), SDL_GPU_TEXTUREUSAGE_DEPTH_STENCIL_TARGET, SkylightGrid::texels)) {
    for (auto& volume : volumes)
        volume = makeTexture(volumeFormat, colorUsage, SkylightGrid::side, SkylightGrid::height);
    std::unique_ptr<SDL_GPUCommandBuffer, decltype(&SDL_CancelGPUCommandBuffer)> command(
        checked(SDL_AcquireGPUCommandBuffer(device()), "acquire command buffer"), SDL_CancelGPUCommandBuffer);
    for (int slice = 0; slice < SkylightGrid::height; ++slice)
        SDL_EndGPURenderPass(slicePass(command.get(), texture(), slice, SDL_GPU_LOADOP_CLEAR));
    checked(SDL_SubmitGPUCommandBuffer(command.release()), "clear initial volume");
}

Matrix Skylight::begin(Vector3 focus) {
    auto* command = commands();
    if (!command || active)
        throw std::logic_error("Skylight requires an active frame and no open cover pass");
    SDL_GPUColorTargetInfo color{};
    color.texture = cover.get();
    color.clear_color = {-1000, 0, 0, 0};
    color.load_op = SDL_GPU_LOADOP_CLEAR;
    color.store_op = SDL_GPU_STOREOP_STORE;
    color.cycle = true;
    SDL_GPUDepthStencilTargetInfo z{};
    z.texture = depth.get();
    z.clear_depth = 1;
    z.load_op = SDL_GPU_LOADOP_CLEAR;
    z.store_op = SDL_GPU_STOREOP_DONT_CARE;
    z.stencil_load_op = SDL_GPU_LOADOP_DONT_CARE;
    z.stencil_store_op = SDL_GPU_STOREOP_DONT_CARE;
    z.cycle = true;
    active.reset(checked(SDL_BeginGPURenderPass(command, &color, 1, &z), "begin cover pass"));
    return grid.locate(focus);
}

void Skylight::finish() {
    if (!active) throw std::logic_error("No open cover pass");
    active.reset();
    grid.restart();
}

void Skylight::advance() {
    if (active) throw std::logic_error("Finish the cover pass before baking skylight");
    if (!grid.baking()) return;
    auto* command = commands();
    if (!command) throw std::logic_error("Baking skylight requires an active frame");
    const SDL_GPUTextureSamplerBinding input{cover.get(), sampler.get()};
    grid.advance([&](int target, int slice) {
        auto* pass = slicePass(command, volumes[target].get(), slice, SDL_GPU_LOADOP_DONT_CARE);
        SDL_BindGPUGraphicsPipeline(pass, pipeline.get());
        SDL_BindGPUFragmentSamplers(pass, 0, &input, 1);
        const Vector4 draw{static_cast<float>(slice), 0, 0, 0};
        static_assert(sizeof(draw) == 16);
        SDL_PushGPUFragmentUniformData(command, 0, &draw, sizeof(draw));
        SDL_DrawGPUPrimitives(pass, 3, 1, 0, 0);
        SDL_EndGPURenderPass(pass);
    });
}
} // namespace rpc::gpu
