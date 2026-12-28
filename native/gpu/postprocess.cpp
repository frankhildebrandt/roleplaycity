#include "postprocess.hpp"
#include "display.hpp"
#include "shader.hpp"

#include <SDL3/SDL_log.h>

#include <algorithm>
#include <cstddef>
#include <stdexcept>
#include <utility>

namespace rpc::gpu {
namespace {
constexpr auto rgba = SDL_GPU_TEXTUREFORMAT_R8G8B8A8_UNORM;

PipelineHandle makePipeline() {
    const ShaderHandle vertex(loadShader("screen.vs")), fragment(loadShader("post.fs"));
    SDL_GPUColorTargetDescription output{};
    output.format = rgba;
    SDL_GPUGraphicsPipelineCreateInfo info{};
    info.vertex_shader = vertex.get();
    info.fragment_shader = fragment.get();
    info.primitive_type = SDL_GPU_PRIMITIVETYPE_TRIANGLELIST;
    info.rasterizer_state.enable_depth_clip = true;
    info.multisample_state.sample_count = SDL_GPU_SAMPLECOUNT_1;
    info.target_info.color_target_descriptions = &output;
    info.target_info.num_color_targets = 1;
    PipelineHandle pipeline(SDL_CreateGPUGraphicsPipeline(device(), &info));
    if (!pipeline) throw std::runtime_error(std::string("create pipeline: ") + SDL_GetError());
    return pipeline;
}

SamplerHandle makeSampler(SDL_GPUFilter filter) {
    SDL_GPUSamplerCreateInfo info{};
    info.min_filter = info.mag_filter = filter;
    info.address_mode_u = info.address_mode_v = info.address_mode_w =
        SDL_GPU_SAMPLERADDRESSMODE_CLAMP_TO_EDGE;
    SamplerHandle sampler(SDL_CreateGPUSampler(device(), &info));
    if (!sampler) throw std::runtime_error(std::string("create sampler: ") + SDL_GetError());
    return sampler;
}
} // namespace

// Lua still supplies GLSL. SDL loads the matching offline pair through the asset loader.
bool PostProcess::setup(const std::string&) {
    active = false;
    depthMap = nullptr;
    resetHistory();
    color.reset();
    try {
        program = {makePipeline(), makeSampler(SDL_GPU_FILTER_LINEAR), makeSampler(SDL_GPU_FILTER_NEAREST)};
        return true;
    } catch (const std::runtime_error& error) {
        program = {};
        SDL_LogWarn(SDL_LOG_CATEGORY_GPU, "Postprocess: %s, rendering directly", error.what());
        return false;
    }
}

bool PostProcess::resize(Uint32 w, Uint32 h) {
    if (color && targetWidth == w && targetHeight == h) return true;
    resetHistory();
    SDL_GPUTextureCreateInfo info{};
    info.type = SDL_GPU_TEXTURETYPE_2D;
    info.format = rgba;
    info.usage = SDL_GPU_TEXTUREUSAGE_COLOR_TARGET | SDL_GPU_TEXTUREUSAGE_SAMPLER;
    info.width = w;
    info.height = h;
    info.layer_count_or_depth = info.num_levels = 1;
    info.sample_count = SDL_GPU_SAMPLECOUNT_1;
    color.reset(SDL_CreateGPUTexture(device(), &info));
    if (!color) {
        SDL_LogWarn(SDL_LOG_CATEGORY_GPU, "Postprocess: create world target: %s", SDL_GetError());
        return false;
    }
    targetWidth = w;
    targetHeight = h;
    return true;
}

bool PostProcess::begin(float motion, float blur, float focus, int quality, float seconds) {
    active = hasCamera = false;
    depthMap = nullptr;
    const auto w = width(), h = height();
    if (!program.pipeline || !device() || !commands() || !canvas() || !w || !h) {
        resetHistory();
        return false;
    }
    if (!resize(w, h)) return false;
    draw = {};
    draw.lens = {std::clamp(motion, 0.0f, 1.0f), std::clamp(blur, 0.0f, 1.0f), focus};
    draw.rayCount = std::clamp(quality, 0, 2);
    dt = seconds;
    active = true;
    return true;
}

void PostProcess::camera(Vector3 eye, Vector3 sun, Matrix view, Matrix projection) {
    if (!active) return;
    const PostCamera current(eye, view, projection);
    draw.cameraProjection = MatrixToFloatV(current.projection);
    draw.lightDirection = Vector3Transform(sun, current.rotation);
    hasCamera = true;
    if (draw.lens.x <= 0) {
        resetHistory();
        return;
    }
    if (previous && current.hasMotion(*previous, dt)) {
        draw.lens.x *= std::min(1.5f, 1.0f / (90.0f * dt));
        draw.previousClip = MatrixToFloatV(current.toPreviousClip(*previous));
    } else {
        draw.lens.x = 0;
    }
    previous = current;
}

bool PostProcess::render(SDL_GPUCommandBuffer* command, SDL_GPUTexture* output, SDL_GPUTexture* depth) const {
    static_assert(sizeof(Draw) == 176 && offsetof(Draw, cameraProjection) == 0 &&
                  offsetof(Draw, previousClip) == 64 && offsetof(Draw, lens) == 128 &&
                  offsetof(Draw, lightDirection) == 144 && offsetof(Draw, rayCount) == 156 &&
                  offsetof(Draw, antialias) == 160);
    SDL_GPUColorTargetInfo target{};
    target.texture = output;
    target.load_op = SDL_GPU_LOADOP_DONT_CARE;
    target.store_op = SDL_GPU_STOREOP_STORE;
    auto* pass = SDL_BeginGPURenderPass(command, &target, 1, nullptr);
    if (!pass) {
        SDL_LogWarn(SDL_LOG_CATEGORY_GPU, "Postprocess: begin render pass: %s", SDL_GetError());
        return false;
    }
    SDL_BindGPUGraphicsPipeline(pass, program.pipeline.get());
    const SDL_GPUTextureSamplerBinding inputs[]{{color.get(), program.linear.get()},
                                                {depth, program.nearest.get()}};
    SDL_BindGPUFragmentSamplers(pass, 0, inputs, 2);
    SDL_PushGPUFragmentUniformData(command, 0, &draw, sizeof(Draw));
    SDL_DrawGPUPrimitives(pass, 3, 1, 0, 0);
    SDL_EndGPURenderPass(pass);
    return true;
}

// Keep the world and its signs visible if the post pass cannot run. The HUD follows on the canvas.
void PostProcess::finish() {
    if (!active) return;
    active = false;
    auto* depth = std::exchange(depthMap, nullptr);
    auto* command = commands();
    auto* output = canvas();
    if (!command || !output) {
        resetHistory();
        return;
    }
    if (hasCamera && depth && render(command, output, depth)) return;
    resetHistory();
    SDL_GPUBlitInfo copy{};
    copy.source = {color.get(), 0, 0, 0, 0, targetWidth, targetHeight};
    copy.destination = {output, 0, 0, 0, 0, width(), height()};
    copy.load_op = SDL_GPU_LOADOP_DONT_CARE;
    copy.filter = SDL_GPU_FILTER_NEAREST;
    SDL_BlitGPUTexture(command, &copy);
}
} // namespace rpc::gpu
