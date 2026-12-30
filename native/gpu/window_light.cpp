#include "window_light.hpp"
#include "shader.hpp"
#include "graphics/geometry.hpp"

#include <span>
#include <stdexcept>
#include <string>

namespace rpc::gpu {
namespace {
// Windows above the layers light nobody. The top layer ends 30 m above the corner of the block.
constexpr float ceiling = 36;
constexpr auto format = SDL_GPU_TEXTUREFORMAT_R16G16B16A16_FLOAT;

// The light of all windows adds up in every slice.
SDL_GPUGraphicsPipeline* createPipeline() {
    const ShaderHandle vertex(loadShader("windows.vs")), fragment(loadShader("windows.fs"));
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
    auto* pipeline = SDL_CreateGPUGraphicsPipeline(device(), &info);
    if (!pipeline) throw std::runtime_error(std::string("GPU windows: ") + SDL_GetError());
    return pipeline;
}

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
        volume = squareTexture(format, SDL_GPU_TEXTUREUSAGE_SAMPLER, side, layers);
}

WindowLight::WindowLight()
    : pipeline(createPipeline()), sampler(createSampler()), buffer(Uint32(limit * sizeof(LitWindow))),
      nothing(squareTexture(format, SDL_GPU_TEXTUREUSAGE_SAMPLER, 2, 2)) {}

void WindowLight::show(bool withLamps, bool withDaylight) {
    lamps = withLamps;
    daylight = withDaylight;
    const bool wanted = lamps || daylight;
    if (wanted == volumes.has_value()) return;
    volumes.reset();
    if (wanted) volumes.emplace();
}

void WindowLight::gather(const DrawList& scenery, Vector3 origin) {
    windows.clear();
    if (!volumes) return;
    scenery.meshes([&](const SceneryMesh& mesh, const Matrix& model) {
        for (const auto& window : mesh.windows)
            if (window.clear() ? daylight : lamps) windows.push_back(window.placed(model, origin));
    });
    const auto unreachable = [](const LitWindow& window) { return window.center.y > ceiling; };
    std::erase_if(windows, unreachable);
    if (windows.size() > limit) windows.resize(limit);
}

void WindowLight::upload() const {
    const auto bytes = std::as_bytes(std::span(windows));
    if (bytes.empty()) return;
    buffer.stage(bytes);
    auto* pass = SDL_BeginGPUCopyPass(commands());
    if (!pass) return;
    buffer.copy(pass, Uint32(bytes.size()));
    SDL_EndGPUCopyPass(pass);
}

void WindowLight::bake(int target, int slice, SDL_GPUTexture* fromAbove) {
    if (!volumes || slice >= layers) return;
    if (slice == 0) upload();
    PassHandle pass(volumes->planes.begin(commands(), {}));
    if (!windows.empty()) {
        const Vector4 draw{float(slice), 0, 0, 0};
        auto* storage = buffer.get();
        const SDL_GPUTextureSamplerBinding heights{fromAbove, sampler.get()};
        SDL_BindGPUGraphicsPipeline(pass.get(), pipeline.get());
        SDL_BindGPUVertexStorageBuffers(pass.get(), 0, &storage, 1);
        SDL_BindGPUVertexSamplers(pass.get(), 0, &heights, 1);
        SDL_PushGPUVertexUniformData(commands(), 0, &draw, sizeof(draw));
        SDL_PushGPUFragmentUniformData(commands(), 0, &draw, sizeof(draw));
        SDL_DrawGPUPrimitives(pass.get(), 4, Uint32(windows.size()), 0, 0);
    }
    pass.reset();
    volumes->planes.store(commands(), volumes->light[target].get(), slice);
    volumes->filled[target] = slice + SlicePlanes::count == layers;
}
} // namespace rpc::gpu
