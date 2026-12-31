// Standalone SDL GPU test. Run in a directory containing shaders/gpu, without a window or swapchain.
#include "gpu/display.hpp"
#include "gpu/shader.hpp"

#include <SDL3/SDL.h>

#include <array>
#include <cstdio>
#include <memory>
#include <stdexcept>
#include <string_view>

namespace {
SDL_GPUDevice* gpu;
constexpr auto rgba = SDL_GPU_TEXTUREFORMAT_R8G8B8A8_UNORM;
constexpr auto srgb = SDL_GPU_TEXTUREFORMAT_R8G8B8A8_UNORM_SRGB;

template <typename T> T check(T value) {
    if (!value) throw std::runtime_error(SDL_GetError());
    return value;
}

template <auto release, typename T> auto own(T* handle) {
    auto drop = [](T* value) { release(gpu, value); };
    return std::unique_ptr<T, decltype(drop)>(check(handle), drop);
}

// Bake the actual grass material and check both render targets after a GPU round trip.
void bake(SDL_GPUGraphicsPipeline* pipeline) {
    constexpr Uint32 side = 8, bytes = side * side * 4;
    SDL_GPUTextureCreateInfo texture{};
    texture.usage = SDL_GPU_TEXTUREUSAGE_COLOR_TARGET;
    texture.width = texture.height = side;
    texture.num_levels = texture.layer_count_or_depth = 1;
    texture.format = srgb;
    auto color = own<SDL_ReleaseGPUTexture>(SDL_CreateGPUTexture(gpu, &texture));
    texture.format = rgba;
    auto relief = own<SDL_ReleaseGPUTexture>(SDL_CreateGPUTexture(gpu, &texture));
    SDL_GPUTransferBufferCreateInfo transfer{SDL_GPU_TRANSFERBUFFERUSAGE_DOWNLOAD, 2 * bytes, 0};
    auto buffer = own<SDL_ReleaseGPUTransferBuffer>(SDL_CreateGPUTransferBuffer(gpu, &transfer));

    SDL_GPUColorTargetInfo targets[2]{};
    targets[0].texture = color.get();
    targets[1].texture = relief.get();
    for (auto& target : targets) {
        target.load_op = SDL_GPU_LOADOP_CLEAR;
        target.store_op = SDL_GPU_STOREOP_STORE;
    }
    struct alignas(16) Draw {
        Sint32 layer;
        float side;
    };
    static_assert(sizeof(Draw) == 16);
    const Draw draw{0, side};
    auto* command = check(SDL_AcquireGPUCommandBuffer(gpu));
    auto* pass = check(SDL_BeginGPURenderPass(command, targets, 2, nullptr));
    SDL_BindGPUGraphicsPipeline(pass, pipeline);
    SDL_PushGPUFragmentUniformData(command, 0, &draw, sizeof(draw));
    SDL_DrawGPUPrimitives(pass, 3, 1, 0, 0);
    SDL_EndGPURenderPass(pass);
    auto* copy = check(SDL_BeginGPUCopyPass(command));
    for (Uint32 i = 0; i < 2; ++i) {
        const SDL_GPUTextureRegion region{targets[i].texture, 0, 0, 0, 0, 0, side, side, 1};
        const SDL_GPUTextureTransferInfo destination{buffer.get(), i * bytes, side, side};
        SDL_DownloadFromGPUTexture(copy, &region, &destination);
    }
    SDL_EndGPUCopyPass(copy);
    check(SDL_SubmitGPUCommandBuffer(command));
    check(SDL_WaitForGPUIdle(gpu));
    auto* pixels = static_cast<Uint8*>(check(SDL_MapGPUTransferBuffer(gpu, buffer.get(), false)));
    const auto* center = pixels + 4 * (side / 2 * side + side / 2);
    std::printf("  grass RGB %d %d %d, roughness %d\n", center[0], center[1], center[2], center[bytes + 2]);
    const bool visible = center[0] > 0 && center[1] > center[2] && center[bytes + 2] > 0;
    SDL_UnmapGPUTransferBuffer(gpu, buffer.get());
    if (!visible) throw std::runtime_error("expected a green pixel and nonzero roughness");
}

void link(const char* vs, const char* fs, bool maskedShadow = false) {
    std::printf("  %s + %s%s\n", vs, fs, maskedShadow ? " (masked shadow)" : "");
    auto vertex = own<SDL_ReleaseGPUShader>(rpc::gpu::loadShader(vs));
    auto fragment = own<SDL_ReleaseGPUShader>(rpc::gpu::loadShader(fs));
    const std::string_view input(vs), output(fs);
    SDL_GPUGraphicsPipelineCreateInfo info{};
    info.vertex_shader = vertex.get();
    info.fragment_shader = fragment.get();
    info.rasterizer_state.enable_depth_clip = true;
    if (input == "glow.vs") info.primitive_type = SDL_GPU_PRIMITIVETYPE_TRIANGLESTRIP;
    const bool material = output == "bake.fs", depthOnly = output == "depth.fs" || maskedShadow;
    SDL_GPUColorTargetDescription targets[2]{};
    targets[0].format = rgba;
    if (material) targets[0].format = srgb;
    if (output == "cover.fs") targets[0].format = SDL_GPU_TEXTUREFORMAT_R16G16_FLOAT;
    if (output == "shafts.fs" || output.starts_with("bloom_"))
        targets[0].format = SDL_GPU_TEXTUREFORMAT_R16G16B16A16_FLOAT;
    targets[1].format = rgba;
    info.target_info.color_target_descriptions = targets;
    info.target_info.num_color_targets = material ? 2 : depthOnly ? 0 : 1;
    info.target_info.has_depth_stencil_target = depthOnly || (input != "screen.vs" && input != "ink.vs");
    info.target_info.depth_stencil_format = SDL_GPU_TEXTUREFORMAT_D16_UNORM;
    if (depthOnly) {
        info.depth_stencil_state.enable_depth_test = true;
        info.depth_stencil_state.enable_depth_write = true;
        info.depth_stencil_state.compare_op =
            input == "screen.vs" ? SDL_GPU_COMPAREOP_ALWAYS : SDL_GPU_COMPAREOP_LESS;
    }

    SDL_GPUVertexBufferDescription buffer{};
    std::array<SDL_GPUVertexAttribute, 16> attributes{};
    if (input == "ink.vs") {
        buffer.pitch = 24;
        attributes[0] = {0, 0, SDL_GPU_VERTEXELEMENTFORMAT_FLOAT3, 0};
        attributes[1] = {1, 0, SDL_GPU_VERTEXELEMENTFORMAT_FLOAT2, 12};
        attributes[2] = {3, 0, SDL_GPU_VERTEXELEMENTFORMAT_UBYTE4_NORM, 20};
        info.vertex_input_state = {&buffer, 1, attributes.data(), 3};
    } else if (input == "world.vs" || input == "caster.vs" || input == "person.vs") {
        buffer.pitch = attributes.size() * 16;
        Uint32 count = 0;
        const Uint32 slots = input == "person.vs" ? 16 : 6;
        for (Uint32 i = 0; i < slots; ++i) {
            if (i == 4) continue;
            auto format = SDL_GPU_VERTEXELEMENTFORMAT_FLOAT3;
            if (i == 1 || i == 5) format = SDL_GPU_VERTEXELEMENTFORMAT_FLOAT2;
            if (i == 3) format = SDL_GPU_VERTEXELEMENTFORMAT_UBYTE4_NORM;
            if (i == 7 || i == 8) format = SDL_GPU_VERTEXELEMENTFORMAT_FLOAT4;
            attributes[count++] = {i, 0, format, i * 16};
        }
        info.vertex_input_state = {&buffer, 1, attributes.data(), count};
    }
    auto pipeline = own<SDL_ReleaseGPUGraphicsPipeline>(SDL_CreateGPUGraphicsPipeline(gpu, &info));
    if (material) bake(pipeline.get());
}
} // namespace

SDL_GPUDevice* rpc::gpu::device() {
    return ::gpu;
}

int main(int argc, char** argv) {
    if (argc < 2 || argc % 2 ||
        (std::string_view(argv[1]) != "metal" && std::string_view(argv[1]) != "vulkan")) {
        std::fprintf(stderr, "usage: smoke metal|vulkan [vertex.vs fragment.fs ...]\n");
        return 2;
    }
    SDL_SetHint(SDL_HINT_MAC_BACKGROUND_APP, "1");
    SDL_SetHint(SDL_HINT_ASSERT, "abort");
    try {
        check(SDL_Init(SDL_INIT_VIDEO));
        const auto start = SDL_GetTicks();
        gpu =
            check(SDL_CreateGPUDevice(SDL_GPU_SHADERFORMAT_SPIRV | SDL_GPU_SHADERFORMAT_MSL, true, argv[1]));
        if (SDL_GetGPUDeviceDriver(gpu) != std::string_view(argv[1]))
            throw std::runtime_error("unexpected GPU driver");
        if (argc == 2) {
            link("screen.vs", "bake.fs");
            link("screen.vs", "skylight.fs");
            link("screen.vs", "depth.fs");
            link("world.vs", "world.fs");
            link("world.vs", "canopy.fs");
            link("world.vs", "lacquer.fs");
            link("world.vs", "ground.fs");
            link("world.vs", "casement.fs");
            link("world.vs", "water.fs");
            link("world.vs", "sky.fs");
            link("world.vs", "object.fs");
            link("world.vs", "weather.fs");
            link("world.vs", "card.fs");
            link("grass.vs", "grass.fs");
            link("runoff.vs", "weather.fs");
            link("tracks.vs", "tracks.fs");
            link("puffs.vs", "steam.fs");
            link("world.vs", "transition.fs");
            link("caster.vs", "depth.fs");
            link("caster.vs", "cover.fs");
            link("person.vs", "person.fs");
            link("person.vs", "person.fs", true);
            link("person.vs", "skin.fs");
            link("person.vs", "hair.fs");
            link("person.vs", "strands.fs");
            link("person.vs", "garment.fs");
            link("person.vs", "fabric.fs");
            link("person.vs", "depth.fs");
            link("glow.vs", "glow.fs");
            link("ink.vs", "ink.fs");
            link("screen.vs", "post.fs");
            link("screen.vs", "still.fs");
            link("screen.vs", "film.fs");
            link("screen.vs", "present.fs");
            link("screen.vs", "shafts.fs");
            link("screen.vs", "occlusion.fs");
            link("screen.vs", "occlusion_blur.fs");
            link("screen.vs", "bloom_down.fs");
            link("screen.vs", "bloom_up.fs");
        }
        for (int i = 2; i < argc; i += 2)
            link(argv[i], argv[i + 1]);
        std::printf("%s OK in %" SDL_PRIu64 " ms\n", argv[1], SDL_GetTicks() - start);
    } catch (const std::exception& error) {
        std::fprintf(stderr, "%s failed: %s\n", argv[1], error.what());
        if (gpu) SDL_DestroyGPUDevice(gpu);
        SDL_Quit();
        return 1;
    }
    SDL_DestroyGPUDevice(gpu);
    SDL_Quit();
    return 0;
}
