#include "lamp.hpp"
#include "gpu/shader.hpp"

#include <cstring>
#include <stdexcept>
#include <string>

namespace rpc::gpu {
namespace {
template <class T> T checked(T value, const char* operation) {
    if (!value) throw std::runtime_error(std::string("GPU lamps: ") + operation + ": " + SDL_GetError());
    return value;
}

// A renderer can be created before window.begin() or while another renderer still has an open pass.
template <class Record> void submit(Record record) {
    std::unique_ptr<SDL_GPUCommandBuffer, decltype(&SDL_CancelGPUCommandBuffer)> command(
        checked(SDL_AcquireGPUCommandBuffer(device()), "acquire command buffer"), SDL_CancelGPUCommandBuffer);
    record(command.get());
    checked(SDL_SubmitGPUCommandBuffer(command.release()), "submit lamp commands");
}

SDL_GPUCommandBuffer* frameCommands() {
    auto* command = commands();
    if (!command) throw std::logic_error("Lamp shadows require an active frame");
    return command;
}

SDL_GPUGraphicsPipeline* clearPipeline() {
    using Shader = LampHandle<SDL_GPUShader, SDL_ReleaseGPUShader>;
    const Shader vertex(loadShader("screen.vs")), fragment(loadShader("depth.fs"));
    SDL_GPUGraphicsPipelineCreateInfo info{};
    info.vertex_shader = vertex.get();
    info.fragment_shader = fragment.get();
    info.primitive_type = SDL_GPU_PRIMITIVETYPE_TRIANGLELIST;
    info.rasterizer_state.enable_depth_clip = true;
    info.depth_stencil_state.enable_depth_test = true;
    info.depth_stencil_state.enable_depth_write = true;
    info.depth_stencil_state.compare_op = SDL_GPU_COMPAREOP_ALWAYS;
    info.target_info.has_depth_stencil_target = true;
    info.target_info.depth_stencil_format = LampAtlas::format;
    return checked(SDL_CreateGPUGraphicsPipeline(device(), &info), "create tile clear pipeline");
}

SDL_GPURenderPass* start(SDL_GPUCommandBuffer* command, SDL_GPUTexture* depth, int layer,
                         SDL_GPULoadOp load) {
    SDL_GPUDepthStencilTargetInfo target{};
    target.texture = depth;
    target.layer = static_cast<Uint8>(layer);
    target.clear_depth = 1;
    target.load_op = load;
    target.store_op = SDL_GPU_STOREOP_STORE;
    target.stencil_load_op = SDL_GPU_LOADOP_DONT_CARE;
    target.stencil_store_op = SDL_GPU_STOREOP_DONT_CARE;
    return checked(SDL_BeginGPURenderPass(command, nullptr, 0, &target), "begin shadow pass");
}
} // namespace

StorageBuffer::StorageBuffer(Uint32 size) {
    const SDL_GPUBufferCreateInfo info{SDL_GPU_BUFFERUSAGE_GRAPHICS_STORAGE_READ, size, 0};
    const SDL_GPUTransferBufferCreateInfo upload{SDL_GPU_TRANSFERBUFFERUSAGE_UPLOAD, size, 0};
    buffer.reset(checked(SDL_CreateGPUBuffer(device(), &info), "allocate storage"));
    transfer.reset(checked(SDL_CreateGPUTransferBuffer(device(), &upload), "allocate upload buffer"));
}

// Cycle both sides so a second publish cannot overwrite data still used by a draw.
void StorageBuffer::stage(std::span<const std::byte> bytes) const {
    auto* out = checked(SDL_MapGPUTransferBuffer(device(), transfer.get(), true), "map upload buffer");
    std::memcpy(out, bytes.data(), bytes.size());
    SDL_UnmapGPUTransferBuffer(device(), transfer.get());
}

void StorageBuffer::copy(SDL_GPUCopyPass* pass, Uint32 size) const {
    const SDL_GPUTransferBufferLocation source{transfer.get(), 0};
    const SDL_GPUBufferRegion target{buffer.get(), 0, size};
    SDL_UploadToGPUBuffer(pass, &source, &target, true);
}

void StorageBuffer::fill(std::span<const std::byte> bytes) const {
    if (bytes.empty()) return;
    stage(bytes);
    auto* pass = SDL_BeginGPUCopyPass(commands());
    if (!pass) return;
    copy(pass, Uint32(bytes.size()));
    SDL_EndGPUCopyPass(pass);
}

LampBuffers::LampBuffers(Bytes block, Bytes lists)
    : lights(Uint32(block.size())), grid(Uint32(lists.size())) {
    upload(nullptr, block, lists);
}

void LampBuffers::upload(SDL_GPUCommandBuffer* frame, Bytes block, Bytes lists) const {
    lights.stage(block);
    if (!lists.empty()) grid.stage(lists);
    const auto copy = [&](SDL_GPUCommandBuffer* command) {
        auto* pass = checked(SDL_BeginGPUCopyPass(command), "begin upload");
        lights.copy(pass, Uint32(block.size()));
        if (!lists.empty()) grid.copy(pass, Uint32(lists.size()));
        SDL_EndGPUCopyPass(pass);
    };
    if (frame)
        copy(frame);
    else
        submit(copy);
}

LampAtlas::LampAtlas(Uint32 extent, Uint32 layers) : wipe(clearPipeline()) {
    SDL_GPUTextureCreateInfo info{};
    info.type = SDL_GPU_TEXTURETYPE_2D_ARRAY;
    info.format = format;
    info.usage = SDL_GPU_TEXTUREUSAGE_DEPTH_STENCIL_TARGET | SDL_GPU_TEXTUREUSAGE_SAMPLER;
    info.width = info.height = extent;
    info.layer_count_or_depth = layers;
    info.num_levels = 1;
    depth.reset(checked(SDL_CreateGPUTexture(device(), &info), "create shadow atlas"));
    submit([&](SDL_GPUCommandBuffer* command) {
        for (Uint32 face = 0; face < layers; ++face)
            SDL_EndGPURenderPass(start(command, depth.get(), face, SDL_GPU_LOADOP_CLEAR));
    });
}

// LOAD preserves all other lamps on this face. The triangle resets just the selected tile to far depth.
SDL_GPURenderPass* LampAtlas::begin(int layer, const SDL_Rect& tile) const {
    auto* pass = start(frameCommands(), depth.get(), layer, SDL_GPU_LOADOP_LOAD);
    aim(pass, tile);
    SDL_BindGPUGraphicsPipeline(pass, wipe.get());
    SDL_DrawGPUPrimitives(pass, 3, 1, 0, 0);
    return pass;
}

SDL_GPURenderPass* LampAtlas::clear(int layer) const {
    return start(frameCommands(), depth.get(), layer, SDL_GPU_LOADOP_CLEAR);
}

void LampAtlas::aim(SDL_GPURenderPass* pass, const SDL_Rect& tile) const {
    const SDL_GPUViewport viewport{float(tile.x), float(tile.y), float(tile.w), float(tile.h), 0, 1};
    SDL_SetGPUViewport(pass, &viewport);
    SDL_SetGPUScissor(pass, &tile);
}
} // namespace rpc::gpu
