// Standalone SDL GPU pixel regression. No window, swapchain, game client or audio device.
#include "gpu/canvas.hpp"
#include "gpu/display.hpp"
#include "gpu/paint.hpp"

#include <SDL3/SDL.h>
#include <raymath.h>

#include <array>
#include <cstdio>
#include <memory>
#include <stdexcept>
#include <string>
#include <utility>

namespace {
using namespace rpc::gpu;
constexpr Uint32 w = 128, h = 96;
constexpr auto rgba = SDL_GPU_TEXTUREFORMAT_R8G8B8A8_UNORM;
constexpr Color black{0, 0, 0, 255}, red{255, 0, 0, 255}, green{0, 255, 0, 255}, blue{0, 0, 255, 255};
SDL_GPUDevice* gpu;
SDL_GPUCommandBuffer* frame;
SDL_GPUTexture* screen;
int logicalW = w / 2, logicalH = h / 2;

template <typename T> T check(T value) {
    if (!value) throw std::runtime_error(SDL_GetError());
    return value;
}

auto target(SDL_GPUTextureFormat format, SDL_GPUSampleCount samples) {
    SDL_GPUTextureCreateInfo info{};
    info.format = format;
    info.usage =
        format == rgba ? SDL_GPU_TEXTUREUSAGE_COLOR_TARGET : SDL_GPU_TEXTUREUSAGE_DEPTH_STENCIL_TARGET;
    info.width = w;
    info.height = h;
    info.layer_count_or_depth = info.num_levels = 1;
    info.sample_count = samples;
    auto drop = [](SDL_GPUTexture* texture) { SDL_ReleaseGPUTexture(gpu, texture); };
    return std::unique_ptr<SDL_GPUTexture, decltype(drop)>(check(SDL_CreateGPUTexture(gpu, &info)), drop);
}

// Compare the entire drawable, including untouched pixels and both sides of each clip boundary.
template <typename Expected> void verify(const char* name, Expected expected) {
    flushInk();
    const SDL_GPUTransferBufferCreateInfo info{SDL_GPU_TRANSFERBUFFERUSAGE_DOWNLOAD, 4 * w * h, 0};
    auto* transfer = check(SDL_CreateGPUTransferBuffer(gpu, &info));
    const SDL_GPUTextureRegion source{screen, 0, 0, 0, 0, 0, w, h, 1};
    const SDL_GPUTextureTransferInfo destination{transfer, 0, w, h};
    auto* copy = check(SDL_BeginGPUCopyPass(frame));
    SDL_DownloadFromGPUTexture(copy, &source, &destination);
    SDL_EndGPUCopyPass(copy);
    check(SDL_SubmitGPUCommandBuffer(std::exchange(frame, nullptr)));
    check(SDL_WaitForGPUIdle(gpu));
    const auto* pixels = static_cast<Color*>(check(SDL_MapGPUTransferBuffer(gpu, transfer, false)));
    std::string mismatch;
    for (Uint32 y = 0; y < h && mismatch.empty(); ++y) {
        for (Uint32 x = 0; x < w; ++x) {
            const auto actual = pixels[y * w + x], want = expected(x, y);
            if (actual.r == want.r && actual.g == want.g && actual.b == want.b && actual.a == want.a)
                continue;
            char text[200];
            std::snprintf(text, sizeof(text), "%s (%u,%u) got %u,%u,%u,%u expected %u,%u,%u,%u", name, x, y,
                          actual.r, actual.g, actual.b, actual.a, want.r, want.g, want.b, want.a);
            mismatch = text;
            break;
        }
    }
    SDL_UnmapGPUTransferBuffer(gpu, transfer);
    SDL_ReleaseGPUTransferBuffer(gpu, transfer);
    if (!mismatch.empty()) throw std::runtime_error(mismatch);
}

// Draw a two-by-two atlas at native resolution, then sample its single-texel mip.
void tile(Atlas atlas, float x, float size) {
    const Ink a{{x, 0, 0}, {0, 0}, WHITE}, b{{x, size, 0}, {0, 1}, WHITE};
    const Ink c{{x + size, size, 0}, {1, 1}, WHITE}, d{{x + size, 0, 0}, {1, 0}, WHITE};
    paint(std::array{a, b, c, a, c, d}, atlas, false, false);
}

void hud() {
    const Color colors[]{red, green, blue, WHITE};
    const auto atlas = check(makeAtlas(2, 2, reinterpret_cast<const unsigned char*>(colors)));
    frame = check(SDL_AcquireGPUCommandBuffer(gpu));
    Painter painter;
    painter.rect(0, 0, 64, 48, 0, 0xffffff);
    clear(black);
    scissor(-2, 1, 7, 5);
    painter.rect(0, 0, 64, 48, 0, 0xff0000);
    scissor(62, 46, 80, 80);
    painter.rect(0, 0, 64, 48, 0, 0x00ff00);
    scissor(3, 5, 0, 7);
    painter.rect(0, 0, 64, 48, 0, 0xffffff);
    unclip();
    tile(atlas, 1, 1);
    tile(atlas, 2, 0.5f);
    freeAtlas(atlas);
    flushInk();
    for (int i = 0; i < 100; ++i)
        painter.rect(8, 8, 12, 12, 0, 0x0000ff);
    flushInk();
    painter.rect(12, 12, 4, 4, 0, 0x80ff0000);
    verify("HUD", [&](Uint32 x, Uint32 y) {
        if (x >= 2 && x < 4 && y < 2) return colors[2 * y + x - 2];
        if (x == 4 && y == 0) return Color{128, 128, 128, 255};
        if (x < 10 && y >= 2 && y < 12) return red;
        if (x >= 124 && y >= 92) return green;
        if (x >= 24 && x < 32 && y >= 24 && y < 32) return Color{128, 0, 127, 255};
        if (x >= 16 && x < 40 && y >= 16 && y < 40) return blue;
        return black;
    });
}

// Floating-point scaling puts both integral left and top edges just below the intended pixel.
void fractionalClip() {
    logicalW = 98;
    logicalH = 88;
    frame = check(SDL_AcquireGPUCommandBuffer(gpu));
    clear(black);
    scissor(49, 55, INT32_MAX, INT32_MAX);
    Painter{}.rect(0, 0, 98, 88, 0, 0x00ff00);
    unclip();
    verify("fractional clip", [](Uint32 x, Uint32 y) { return x >= 64 && y >= 60 ? green : black; });
    logicalW = w / 2;
    logicalH = h / 2;
}

// Start with an opaque blue scene at depth 0.5, as if submitted by the world renderer.
void geometry(SDL_GPUTexture* color, SDL_GPUTexture* depth) {
    SDL_GPUColorTargetInfo target{};
    target.texture = color;
    target.clear_color = {0, 0, 1, 1};
    target.load_op = SDL_GPU_LOADOP_CLEAR;
    target.store_op = SDL_GPU_STOREOP_STORE;
    SDL_GPUDepthStencilTargetInfo z{};
    z.texture = depth;
    z.load_op = SDL_GPU_LOADOP_CLEAR;
    z.store_op = SDL_GPU_STOREOP_STORE;
    z.clear_depth = 0.5f;
    auto* pass = check(SDL_BeginGPURenderPass(frame, &target, 1, &z));
    SDL_EndGPURenderPass(pass);
}

void plane(float left, float right, float z, Color tint, bool test = true) {
    const Ink a{{left, 1, z}, {}, tint}, b{{left, -1, z}, {}, tint};
    const Ink c{{right, -1, z}, {}, tint}, d{{right, 1, z}, {}, tint};
    paint(std::array{a, b, c, a, c, d}, 0, true, test);
}

// Reversed depth puts the near plane at one. Test read-only depth, clipping and the empty resolve.
void world(SDL_GPUSampleCount samples, SDL_GPUTextureFormat format) {
    const bool msaa = samples != SDL_GPU_SAMPLECOUNT_1;
    auto color = msaa ? target(rgba, samples) : nullptr;
    auto depth = target(format, samples);
    auto* output = msaa ? color.get() : screen;
    for (bool empty : {false, true}) {
        frame = check(SDL_AcquireGPUCommandBuffer(gpu));
        geometry(output, depth.get());
        sceneInk({568, 2, 3442}, MatrixIdentity(), output, depth.get(), samples, msaa ? screen : nullptr,
                 format);
        if (!empty) {
            plane(-1, 0, 0.875f, green);
            plane(-1, 0, 0.625f, red);
            plane(-1, 1, 0.25f, green);
            plane(0, 0.5f, 0.125f, green, false);
            plane(-1, 1, 1.125f, blue);
            plane(1, 0.5f, 0.75f, red);
            stroke({-1, 0, 0.1f}, {1, 0, 0.1f}, WHITE, true);
            Painter guides;
            guides.depth(false);
            guides.line3d(567, 2.78125f, 3442.75f, 569, 2.78125f, 3442.75f, 0xffffff);
        }
        flushInk();
        sceneInk({}, {}, nullptr, nullptr, SDL_GPU_SAMPLECOUNT_1);
        Painter{}.rect(0, 0, 1, 1, 0, 0xffffff);
        verify("world", [empty](Uint32 x, Uint32 y) {
            if (x < 2 && y < 2) return WHITE;
            if (empty) return blue;
            if (y == 10) return WHITE;
            return x < 64 ? red : x < 96 ? green : blue;
        });
    }
    std::printf("  %dx, D%d\n", 1 << samples, format == SDL_GPU_TEXTUREFORMAT_D32_FLOAT ? 32 : 16);
}

void run() {
    auto canvas = target(rgba, SDL_GPU_SAMPLECOUNT_1);
    screen = canvas.get();
    frame = check(SDL_AcquireGPUCommandBuffer(gpu));
    constexpr Color background{25, 79, 115, 93};
    clear(background);
    verify("initial clear", [background](Uint32, Uint32) { return background; });
    hud();
    fractionalClip();
    for (auto format : {SDL_GPU_TEXTUREFORMAT_D32_FLOAT, SDL_GPU_TEXTUREFORMAT_D16_UNORM}) {
        for (auto samples :
             {SDL_GPU_SAMPLECOUNT_1, SDL_GPU_SAMPLECOUNT_2, SDL_GPU_SAMPLECOUNT_4, SDL_GPU_SAMPLECOUNT_8}) {
            if (SDL_GPUTextureSupportsSampleCount(gpu, format, samples) &&
                SDL_GPUTextureSupportsSampleCount(gpu, rgba, samples))
                world(samples, format);
        }
    }
    shutdownInk();
    hud();
}
} // namespace

namespace rpc::gpu {
SDL_GPUDevice* device() {
    return ::gpu;
}
SDL_GPUCommandBuffer* commands() {
    return frame;
}
SDL_GPUTexture* canvas() {
    return screen;
}
uint32_t width() {
    return w;
}
uint32_t height() {
    return h;
}
int logicalWidth() {
    return logicalW;
}
int logicalHeight() {
    return logicalH;
}
} // namespace rpc::gpu

int main(int argc, char** argv) {
    if (argc != 2) return 2;
    SDL_SetHint(SDL_HINT_MAC_BACKGROUND_APP, "1");
    SDL_SetHint(SDL_HINT_ASSERT, "abort");
    int result = 0;
    try {
        check(SDL_Init(SDL_INIT_VIDEO));
        gpu =
            check(SDL_CreateGPUDevice(SDL_GPU_SHADERFORMAT_MSL | SDL_GPU_SHADERFORMAT_SPIRV, true, argv[1]));
        if (std::string(argv[1]) != SDL_GetGPUDeviceDriver(gpu)) throw std::runtime_error("Wrong GPU driver");
        run();
        std::printf("PASS gpu_canvas %s\n", argv[1]);
    } catch (const std::exception& error) {
        std::fprintf(stderr, "%s: %s\n", argv[1], error.what());
        result = 1;
    }
    if (frame) SDL_CancelGPUCommandBuffer(frame);
    shutdownInk();
    if (gpu) SDL_DestroyGPUDevice(gpu);
    SDL_Quit();
    return result;
}
