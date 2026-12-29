#include "canvas.hpp"
#include "display.hpp"
#include "shader.hpp"

#include <raymath.h>

#include <algorithm>
#include <bit>
#include <compare>
#include <cstddef>
#include <cstring>
#include <map>
#include <memory>
#include <optional>
#include <stdexcept>
#include <string>
#include <utility>
#include <vector>

namespace rpc::gpu {
namespace {
constexpr auto rgba8 = SDL_GPU_TEXTUREFORMAT_R8G8B8A8_UNORM;

template <auto release> struct Release {
    void operator()(auto* value) const { release(device(), value); }
};

template <class T, auto release> using Handle = std::unique_ptr<T, Release<release>>;
using Transfer = Handle<SDL_GPUTransferBuffer, SDL_ReleaseGPUTransferBuffer>;
using Pipeline = Handle<SDL_GPUGraphicsPipeline, SDL_ReleaseGPUGraphicsPipeline>;
using Texture = std::shared_ptr<SDL_GPUTexture>;

template <class T> T checked(T value, const char* operation) {
    if (!value) throw std::runtime_error(std::string("GPU canvas: ") + operation + ": " + SDL_GetError());
    return value;
}

Transfer staging(Uint32 bytes) {
    const SDL_GPUTransferBufferCreateInfo info{SDL_GPU_TRANSFERBUFFERUSAGE_UPLOAD, bytes, 0};
    return Transfer(checked(SDL_CreateGPUTransferBuffer(device(), &info), "allocate upload buffer"));
}

void write(SDL_GPUTransferBuffer* transfer, const void* data, Uint32 bytes) {
    auto* mapped = checked(SDL_MapGPUTransferBuffer(device(), transfer, true), "map upload buffer");
    std::memcpy(mapped, data, bytes);
    SDL_UnmapGPUTransferBuffer(device(), transfer);
}

Texture createAtlas(Uint32 w, Uint32 h, Uint32 levels) {
    SDL_GPUTextureCreateInfo info{};
    info.type = SDL_GPU_TEXTURETYPE_2D;
    info.format = rgba8;
    info.usage = SDL_GPU_TEXTUREUSAGE_SAMPLER | SDL_GPU_TEXTUREUSAGE_COLOR_TARGET;
    info.width = w;
    info.height = h;
    info.layer_count_or_depth = 1;
    info.num_levels = levels;
    return Texture(checked(SDL_CreateGPUTexture(device(), &info), "create atlas"),
                   Release<SDL_ReleaseGPUTexture>{});
}

// Fonts can load between frames. Upload and generate mipmaps without borrowing the display's command buffer.
Texture uploadAtlas(Uint32 w, Uint32 h, const unsigned char* pixels) {
    const auto levels = Uint32(std::bit_width(std::max(w, h)));
    auto texture = createAtlas(w, h, levels);
    const auto bytes = w * h * 4;
    auto transfer = staging(bytes);
    write(transfer.get(), pixels, bytes);
    const SDL_GPUTextureTransferInfo source{transfer.get(), 0, w, h};
    const SDL_GPUTextureRegion target{texture.get(), 0, 0, 0, 0, 0, w, h, 1};
    auto* command = checked(SDL_AcquireGPUCommandBuffer(device()), "acquire atlas upload");
    auto* copy = SDL_BeginGPUCopyPass(command);
    if (!copy) {
        SDL_CancelGPUCommandBuffer(command);
        checked(copy, "begin atlas upload");
    }
    SDL_UploadToGPUTexture(copy, &source, &target, false);
    SDL_EndGPUCopyPass(copy);
    if (levels > 1) SDL_GenerateMipmapsForGPUTexture(command, texture.get());
    checked(SDL_SubmitGPUCommandBuffer(command), "submit atlas upload");
    return texture;
}

struct Scene {
    Vector3 camera;
    Matrix clip;
    SDL_GPUTexture *color, *depth, *resolve;
    SDL_GPUSampleCount samples;
    SDL_GPUTextureFormat depthFormat, colorFormat = rgba8;
};

enum class Primitive { Hud, Sign, Guide };

struct PipelineKey {
    SDL_GPUSampleCount samples;
    SDL_GPUTextureFormat depthFormat, colorFormat;
    Primitive primitive;
    bool test;
    auto operator<=>(const PipelineKey&) const = default;
};

struct Batch {
    SDL_GPUGraphicsPipeline* pipeline;
    Texture atlas;
    SDL_Rect clip;
    Uint32 first, count;
};

struct Canvas {
    Scene scene{};
    bool resolvePending{};
    std::optional<SDL_FColor> background;
    std::optional<SDL_Rect> clip;
    std::vector<Ink> vertices;
    std::vector<Batch> batches;
    std::map<Atlas, Texture> atlases;
    std::map<PipelineKey, Pipeline> pipelines;
    Handle<SDL_GPUShader, SDL_ReleaseGPUShader> vertex, fragment;
    Handle<SDL_GPUSampler, SDL_ReleaseGPUSampler> sampler;
    Handle<SDL_GPUBuffer, SDL_ReleaseGPUBuffer> buffer;
    Transfer transfer;
    Uint32 capacity{};
} ink;

// Atlas zero supplies untinted white for solid primitives and line segments.
const Texture& texture(Atlas id) {
    if (id) return ink.atlases.at(id);
    auto& solid = ink.atlases[0];
    constexpr unsigned char white[]{255, 255, 255, 255};
    if (!solid) solid = uploadAtlas(1, 1, white);
    return solid;
}

// Keep straight-alpha RGB and preserve the coverage of an opaque destination.
SDL_GPUColorTargetDescription colorTarget(SDL_GPUTextureFormat format) {
    SDL_GPUColorTargetDescription target{};
    target.format = format;
    auto& blend = target.blend_state;
    blend.enable_blend = true;
    blend.src_color_blendfactor = SDL_GPU_BLENDFACTOR_SRC_ALPHA;
    blend.src_alpha_blendfactor = SDL_GPU_BLENDFACTOR_ONE;
    blend.dst_color_blendfactor = blend.dst_alpha_blendfactor = SDL_GPU_BLENDFACTOR_ONE_MINUS_SRC_ALPHA;
    blend.color_blend_op = blend.alpha_blend_op = SDL_GPU_BLENDOP_ADD;
    return target;
}

// Never write glyph margins to depth. Cull mirrored letters even when both faces quantize to the same depth.
SDL_GPUGraphicsPipeline* pipeline(PipelineKey style) {
    auto& result = ink.pipelines[style];
    if (result) return result.get();
    if (!ink.vertex) ink.vertex.reset(loadShader("ink.vs"));
    if (!ink.fragment) ink.fragment.reset(loadShader("ink.fs"));
    const SDL_GPUVertexBufferDescription buffer{0, sizeof(Ink), SDL_GPU_VERTEXINPUTRATE_VERTEX, 0};
    const SDL_GPUVertexAttribute attributes[]{
        {0, 0, SDL_GPU_VERTEXELEMENTFORMAT_FLOAT3, offsetof(Ink, position)},
        {1, 0, SDL_GPU_VERTEXELEMENTFORMAT_FLOAT2, offsetof(Ink, uv)},
        {3, 0, SDL_GPU_VERTEXELEMENTFORMAT_UBYTE4_NORM, offsetof(Ink, color)},
    };
    const auto target = colorTarget(style.colorFormat);
    SDL_GPUGraphicsPipelineCreateInfo info{};
    info.vertex_shader = ink.vertex.get();
    info.fragment_shader = ink.fragment.get();
    info.vertex_input_state = {&buffer, 1, attributes, 3};
    info.primitive_type = style.primitive == Primitive::Guide ? SDL_GPU_PRIMITIVETYPE_LINELIST
                                                              : SDL_GPU_PRIMITIVETYPE_TRIANGLELIST;
    if (style.primitive == Primitive::Sign) info.rasterizer_state.cull_mode = SDL_GPU_CULLMODE_BACK;
    info.rasterizer_state.enable_depth_clip = true;
    info.multisample_state.sample_count = style.samples;
    info.depth_stencil_state.enable_depth_test = style.test;
    info.depth_stencil_state.compare_op = SDL_GPU_COMPAREOP_GREATER_OR_EQUAL;
    info.target_info.color_target_descriptions = &target;
    info.target_info.num_color_targets = 1;
    info.target_info.depth_stencil_format = style.depthFormat;
    info.target_info.has_depth_stencil_target = style.depthFormat != SDL_GPU_TEXTUREFORMAT_INVALID;
    result.reset(checked(SDL_CreateGPUGraphicsPipeline(device(), &info), "create pipeline"));
    return result.get();
}

// Merge only adjacent compatible draws. Retain the texture if Lua collects a font before the flush.
void append(std::span<const Ink> vertices, Atlas id, Primitive primitive, bool test) {
    if (vertices.empty()) return;
    const auto& scene = ink.scene;
    const bool world = primitive != Primitive::Hud;
    if (world != (scene.color != nullptr)) throw std::logic_error("Overlay does not match the active scene");
    const SDL_Rect clip = world ? SDL_Rect{} : ink.clip.value_or(SDL_Rect{0, 0, int(width()), int(height())});
    if (!world && SDL_RectEmpty(&clip)) return;
    if (vertices.size() > UINT32_MAX / sizeof(Ink) - ink.vertices.size())
        throw std::length_error("GPU canvas vertex buffer exceeds 4 GiB");
    auto* program = pipeline({scene.samples, scene.depthFormat, scene.colorFormat, primitive, test && scene.depth});
    const auto& atlas = texture(id);
    if (ink.batches.empty() || ink.batches.back().pipeline != program || ink.batches.back().atlas != atlas ||
        !SDL_RectsEqual(&ink.batches.back().clip, &clip)) {
        ink.batches.push_back({program, atlas, clip, Uint32(ink.vertices.size()), 0});
    }
    ink.vertices.insert(ink.vertices.end(), vertices.begin(), vertices.end());
    ink.batches.back().count += Uint32(vertices.size());
}

// Cycle both buffers so multiple flushes can share a command buffer without overwriting earlier draws.
void uploadVertices() {
    const auto bytes = Uint32(ink.vertices.size() * sizeof(Ink));
    if (bytes > ink.capacity) {
        const auto growth = std::bit_ceil(std::max<uint64_t>(bytes, 4096));
        const auto capacity = Uint32(std::min<uint64_t>(UINT32_MAX, growth));
        const SDL_GPUBufferCreateInfo info{SDL_GPU_BUFFERUSAGE_VERTEX, capacity, 0};
        ink.transfer = staging(capacity);
        ink.buffer.reset(checked(SDL_CreateGPUBuffer(device(), &info), "allocate vertices"));
        ink.capacity = capacity;
    }
    write(ink.transfer.get(), ink.vertices.data(), bytes);
    const SDL_GPUTransferBufferLocation source{ink.transfer.get(), 0};
    const SDL_GPUBufferRegion target{ink.buffer.get(), 0, bytes};
    auto* copy = checked(SDL_BeginGPUCopyPass(commands()), "begin vertex upload");
    SDL_UploadToGPUBuffer(copy, &source, &target, true);
    SDL_EndGPUCopyPass(copy);
}

void prepareDraws() {
    if (!ink.sampler) {
        SDL_GPUSamplerCreateInfo info{};
        info.min_filter = info.mag_filter = SDL_GPU_FILTER_LINEAR;
        info.mipmap_mode = SDL_GPU_SAMPLERMIPMAPMODE_LINEAR;
        info.address_mode_u = info.address_mode_v = info.address_mode_w =
            SDL_GPU_SAMPLERADDRESSMODE_CLAMP_TO_EDGE;
        info.max_lod = 32;
        ink.sampler.reset(checked(SDL_CreateGPUSampler(device(), &info), "create atlas sampler"));
    }
    uploadVertices();
}

// Apply logical-to-drawable scaling exactly once through the full render target viewport.
void draw(SDL_GPURenderPass* pass) {
    const bool world = ink.scene.color != nullptr;
    const auto clip = world ? ink.scene.clip : MatrixOrtho(0, logicalWidth(), logicalHeight(), 0, -1, 1);
    const auto matrix = MatrixToFloatV(clip);
    SDL_PushGPUVertexUniformData(commands(), 0, &matrix, sizeof(matrix));
    const Vector4 linearTarget{ink.scene.colorFormat == rgba8 ? 0.0f : 1.0f, 0, 0, 0};
    SDL_PushGPUFragmentUniformData(commands(), 0, &linearTarget, sizeof(linearTarget));
    const SDL_GPUBufferBinding buffer{ink.buffer.get(), 0};
    SDL_BindGPUVertexBuffers(pass, 0, &buffer, 1);
    SDL_GPUGraphicsPipeline* active{};
    for (const auto& batch : ink.batches) {
        if (batch.pipeline != active) {
            active = batch.pipeline;
            SDL_BindGPUGraphicsPipeline(pass, active);
        }
        if (!world) SDL_SetGPUScissor(pass, &batch.clip);
        const SDL_GPUTextureSamplerBinding binding{batch.atlas.get(), ink.sampler.get()};
        SDL_BindGPUFragmentSamplers(pass, 0, &binding, 1);
        SDL_DrawGPUPrimitives(pass, batch.count, 1, batch.first, 0);
    }
}

// Scale integer endpoints before division so an exact pixel edge stays exact at fractional display scales.
std::pair<int, int> clipAxis(int start, int span, int logical, Uint32 pixels) {
    if (span <= 0 || logical <= 0) return {};
    const auto first = std::clamp<int64_t>(start, 0, logical);
    const auto last = std::clamp<int64_t>(int64_t(start) + span, 0, logical);
    const int offset = int(first * pixels / logical);
    return {offset, int((last * pixels + logical - 1) / logical) - offset};
}
} // namespace

static Atlas keep(Texture atlas) {
    static Atlas next = 1;
    const auto id = next++;
    ink.atlases.emplace(id, std::move(atlas));
    return id;
}

Atlas makeAtlas(int width, int height, const unsigned char* rgba) {
    if (!device() || !rgba || width <= 0 || height <= 0) return 0;
    const auto w = Uint32(width), h = Uint32(height);
    if (uint64_t{w} * h > UINT32_MAX / 4) return 0;
    return keep(uploadAtlas(w, h, rgba));
}

Atlas makeViewfinder(int side) {
    return keep(createAtlas(side, side, 1));
}

SDL_GPUTexture* atlasTexture(Atlas atlas) {
    return texture(atlas).get();
}

void freeAtlas(Atlas atlas) {
    if (atlas) ink.atlases.erase(atlas);
}

void paint(std::span<const Ink> triangles, Atlas atlas, bool world, bool depth) {
    append(triangles, atlas, world ? Primitive::Sign : Primitive::Hud, depth);
}

void stroke(Vector3 a, Vector3 b, Color color, bool depth) {
    const Ink line[]{{a, {}, color}, {b, {}, color}};
    append(line, 0, Primitive::Guide, depth);
}

void scissor(int x, int y, int w, int h) {
    const auto [left, wide] = clipAxis(x, w, logicalWidth(), width());
    const auto [top, high] = clipAxis(y, h, logicalHeight(), height());
    ink.clip = SDL_Rect{left, top, wide, high};
}

void clipStudio(SDL_GPURenderPass* pass) {
    if (ink.clip) SDL_SetGPUScissor(pass, &*ink.clip);
}

void unclip() {
    ink.clip.reset();
}

// A full clear supersedes any queued draws to the same target, including an earlier clear.
void clear(Color color) {
    ink.vertices.clear();
    ink.batches.clear();
    ink.background = SDL_FColor{color.r / 255.f, color.g / 255.f, color.b / 255.f, color.a / 255.f};
}

Vector3 eye() {
    return ink.scene.camera;
}

void sceneInk(Vector3 camera, Matrix clip, SDL_GPUTexture* color, SDL_GPUTexture* depth,
              SDL_GPUSampleCount samples, SDL_GPUTexture* resolve, SDL_GPUTextureFormat depthFormat,
              SDL_GPUTextureFormat colorFormat) {
    flushInk();
    if (!color) {
        ink.scene = {};
        return;
    }
    if (samples == SDL_GPU_SAMPLECOUNT_1) resolve = nullptr;
    ink.scene = {camera, clip, color, depth, resolve, samples,
                 depth ? depthFormat : SDL_GPU_TEXTUREFORMAT_INVALID, colorFormat};
    ink.resolvePending = resolve != nullptr;
}

// Resolve even a scene with no visible labels. Preserve both targets for later passes in the same frame.
void flushInk() {
    if (ink.batches.empty() && !ink.background && !ink.resolvePending) return;
    if (!commands()) throw std::logic_error("GPU canvas requires an active frame");
    if (!ink.batches.empty()) prepareDraws();
    const auto& scene = ink.scene;
    SDL_GPUColorTargetInfo target{};
    target.texture = scene.color ? scene.color : canvas();
    target.load_op = ink.background ? SDL_GPU_LOADOP_CLEAR : SDL_GPU_LOADOP_LOAD;
    if (ink.background) target.clear_color = *ink.background;
    target.resolve_texture = scene.resolve;
    target.store_op = scene.resolve ? SDL_GPU_STOREOP_RESOLVE_AND_STORE : SDL_GPU_STOREOP_STORE;
    SDL_GPUDepthStencilTargetInfo depth{};
    depth.texture = scene.depth;
    depth.load_op = SDL_GPU_LOADOP_LOAD;
    depth.store_op = SDL_GPU_STOREOP_STORE;
    depth.stencil_load_op = SDL_GPU_LOADOP_DONT_CARE;
    depth.stencil_store_op = SDL_GPU_STOREOP_DONT_CARE;
    auto* pass = checked(SDL_BeginGPURenderPass(commands(), &target, 1, scene.depth ? &depth : nullptr),
                         "begin overlay pass");
    if (!ink.batches.empty()) draw(pass);
    SDL_EndGPURenderPass(pass);
    ink.vertices.clear();
    ink.batches.clear();
    ink.background.reset();
    ink.resolvePending = false;
}

// Prepare the two scene overlays before the first road sign or construction guide comes into view.
void prepareInk(SDL_GPUTextureFormat depthFormat, SDL_GPUTextureFormat colorFormat) {
    pipeline({SDL_GPU_SAMPLECOUNT_1, SDL_GPU_TEXTUREFORMAT_INVALID, rgba8, Primitive::Hud, false});
    for (bool test : {false, true}) {
        pipeline({SDL_GPU_SAMPLECOUNT_1, depthFormat, colorFormat, Primitive::Sign, test});
        pipeline({SDL_GPU_SAMPLECOUNT_1, depthFormat, colorFormat, Primitive::Guide, test});
    }
}

void shutdownInk() {
    ink = {};
}
} // namespace rpc::gpu
