#include "materials.hpp"
#include "graphics/noise.hpp"
#include "shader.hpp"

#include <bit>
#include <cstddef>
#include <cstring>
#include <memory>
#include <stdexcept>
#include <string>
#include <utility>

namespace rpc::gpu {
namespace {
// One layer per recipe in shaders/material_list.glsl.
constexpr Uint32 layers = 14;
constexpr auto srgb = SDL_GPU_TEXTUREFORMAT_R8G8B8A8_UNORM_SRGB;
constexpr auto linear = SDL_GPU_TEXTUREFORMAT_R8G8B8A8_UNORM;

template <class T> T checked(T value, const char* operation) {
    if (!value) throw std::runtime_error(std::string("GPU materials: ") + operation + ": " + SDL_GetError());
    return value;
}

// Material changes can run between frames or while the current frame has an open render pass.
template <class Record> void submit(Record record) {
    std::unique_ptr<SDL_GPUCommandBuffer, decltype(&SDL_CancelGPUCommandBuffer)> command(
        checked(SDL_AcquireGPUCommandBuffer(device()), "acquire command buffer"), SDL_CancelGPUCommandBuffer);
    record(command.get());
    checked(SDL_SubmitGPUCommandBuffer(command.release()), "submit material commands");
}

TextureHandle texture(Uint32 side, SDL_GPUTextureFormat format, Uint32 count = 1) {
    if (!device()) throw std::logic_error("Materials require an open GPU device");
    SDL_GPUTextureCreateInfo info{};
    info.type = count == 1 ? SDL_GPU_TEXTURETYPE_2D : SDL_GPU_TEXTURETYPE_2D_ARRAY;
    info.format = format;
    info.usage = SDL_GPU_TEXTUREUSAGE_SAMPLER | SDL_GPU_TEXTUREUSAGE_COLOR_TARGET;
    info.width = info.height = side;
    info.layer_count_or_depth = count;
    info.num_levels = Uint32(std::bit_width(side));
    return TextureHandle(checked(SDL_CreateGPUTexture(device(), &info), "create texture"));
}

void uploadNoise(SDL_GPUCommandBuffer* command, SDL_GPUTexture* map) {
    static_assert(sizeof(NoisePixel) == 4);
    const auto pixels = noisePixels();
    constexpr Uint32 bytes = noiseSide * noiseSide * sizeof(NoisePixel);
    const SDL_GPUTransferBufferCreateInfo info{SDL_GPU_TRANSFERBUFFERUSAGE_UPLOAD, bytes, 0};
    Handle<SDL_GPUTransferBuffer, SDL_ReleaseGPUTransferBuffer> transfer(
        checked(SDL_CreateGPUTransferBuffer(device(), &info), "allocate noise upload"));
    auto* out = checked(SDL_MapGPUTransferBuffer(device(), transfer.get(), false), "map noise upload");
    std::memcpy(out, pixels.data(), bytes);
    SDL_UnmapGPUTransferBuffer(device(), transfer.get());
    const SDL_GPUTextureTransferInfo source{transfer.get(), 0, noiseSide, noiseSide};
    const SDL_GPUTextureRegion target{map, 0, 0, 0, 0, 0, noiseSide, noiseSide, 1};
    auto* copy = checked(SDL_BeginGPUCopyPass(command), "begin noise upload");
    SDL_UploadToGPUTexture(copy, &source, &target, false);
    SDL_EndGPUCopyPass(copy);
    SDL_GenerateMipmapsForGPUTexture(command, map);
}

// bake.fs decodes the recipe's RGB before the sRGB target encodes it. Height stays linear in alpha.
PipelineHandle bakePipeline() {
    const ShaderHandle vertex(loadShader("screen.vs")), fragment(loadShader("bake.fs"));
    SDL_GPUColorTargetDescription targets[2]{};
    targets[0].format = srgb;
    targets[1].format = linear;
    SDL_GPUGraphicsPipelineCreateInfo info{};
    info.vertex_shader = vertex.get();
    info.fragment_shader = fragment.get();
    info.primitive_type = SDL_GPU_PRIMITIVETYPE_TRIANGLELIST;
    info.rasterizer_state.enable_depth_clip = true;
    info.target_info.color_target_descriptions = targets;
    info.target_info.num_color_targets = 2;
    return PipelineHandle(checked(SDL_CreateGPUGraphicsPipeline(device(), &info), "create bake pipeline"));
}

// Studios that never bake still need every layer to sample as plain paint with a flat, open surface.
void drawLayers(SDL_GPUCommandBuffer* command, SDL_GPUGraphicsPipeline* pipeline, SDL_GPUTexture* colors,
                SDL_GPUTexture* relief, Uint32 side) {
    struct alignas(16) Draw {
        Sint32 layer;
        float side;
    };
    static_assert(sizeof(Draw) == 16 && offsetof(Draw, layer) == 0 && offsetof(Draw, side) == 4);
    SDL_GPUColorTargetInfo targets[2]{};
    targets[0].texture = colors;
    targets[0].clear_color = {1, 1, 1, 0.5f};
    targets[1].texture = relief;
    targets[1].clear_color = {0.5f, 0.5f, 0.65f, 1};
    for (Uint32 layer = 0; layer < layers; ++layer) {
        for (auto& target : targets) {
            target.layer_or_depth_plane = layer;
            target.load_op = pipeline ? SDL_GPU_LOADOP_DONT_CARE : SDL_GPU_LOADOP_CLEAR;
            target.store_op = SDL_GPU_STOREOP_STORE;
        }
        auto* pass = checked(SDL_BeginGPURenderPass(command, targets, 2, nullptr), "begin material layer");
        if (pipeline) {
            const Draw draw{Sint32(layer), float(side)};
            SDL_BindGPUGraphicsPipeline(pass, pipeline);
            SDL_PushGPUFragmentUniformData(command, 0, &draw, sizeof(draw));
            SDL_DrawGPUPrimitives(pass, 3, 1, 0, 0);
        }
        SDL_EndGPURenderPass(pass);
    }
    if (side > 1) {
        SDL_GenerateMipmapsForGPUTexture(command, colors);
        SDL_GenerateMipmapsForGPUTexture(command, relief);
    }
}
} // namespace

Materials::Materials()
    : noiseMap(texture(noiseSide, linear)), colorMap(texture(1, srgb, layers)),
      reliefMap(texture(1, linear, layers)) {
    submit([&](SDL_GPUCommandBuffer* command) {
        uploadNoise(command, noise());
        drawLayers(command, nullptr, colors(), relief(), 1);
    });
}

// Publish both arrays together only after a successful submission. SDL retires in-flight maps safely.
void Materials::bake(int side) {
    if (side <= 0) throw std::invalid_argument("Material size must be positive");
    if (side == size) return;
    if (!pipeline) pipeline = bakePipeline();
    const auto extent = Uint32(side);
    auto color = texture(extent, srgb, layers);
    auto detail = texture(extent, linear, layers);
    submit([&](SDL_GPUCommandBuffer* command) {
        drawLayers(command, pipeline.get(), color.get(), detail.get(), extent);
    });
    colorMap = std::move(color);
    reliefMap = std::move(detail);
    size = side;
}
} // namespace rpc::gpu
