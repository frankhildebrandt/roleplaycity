#include "swapchain.hpp"
#include "canvas.hpp"
#include "photo/photo.hpp"
#include "display.hpp"

#include <SDL3/SDL.h>
#include <raylib.h>

#include <limits>
#include <memory>
#include <stdexcept>
#include <string_view>
#include <utility>

namespace rpc::gpu {
namespace {
SDL_Window* claimed{};
SDL_GPUTexture* target{};
SDL_GPUTexture* marker{};
SDL_GPUCommandBuffer* buffer{};
uint32_t targetWidth{}, targetHeight{};

// Keep the current frame's attachments intact until the next window.begin().
void resizeTarget() {
    if (target && targetWidth == width() && targetHeight == height()) return;
    SDL_GPUTextureCreateInfo info{};
    info.type = SDL_GPU_TEXTURETYPE_2D;
    info.format = SDL_GPU_TEXTUREFORMAT_R8G8B8A8_UNORM;
    info.usage = SDL_GPU_TEXTUREUSAGE_COLOR_TARGET | SDL_GPU_TEXTUREUSAGE_SAMPLER;
    info.width = width();
    info.height = height();
    info.layer_count_or_depth = info.num_levels = 1;
    info.sample_count = SDL_GPU_SAMPLECOUNT_1;
    auto* next = SDL_CreateGPUTexture(device(), &info);
    if (!next) displayError("create RGBA8 canvas");
    if (target) SDL_ReleaseGPUTexture(device(), target);
    target = next;
    targetWidth = info.width;
    targetHeight = info.height;
    if (!marker && std::string_view(SDL_GetGPUDeviceDriver(device())) == "vulkan") {
        info.width = info.height = 1;
        marker = SDL_CreateGPUTexture(device(), &info);
        if (!marker) displayError("allocate canvas marker");
    }
}

// Vulkan in SDL 3.4 may move a render target when a separate mesh upload is submitted.
// Register a transfer on the drawing command buffer to keep all passes on the same allocation.
void retainCanvas() {
    if (!marker) return;
    auto* copy = SDL_BeginGPUCopyPass(buffer);
    if (!copy) displayError("begin canvas transfer");
    const SDL_GPUTextureLocation source{target, 0, 0, 0, 0, 0};
    const SDL_GPUTextureLocation destination{marker, 0, 0, 0, 0, 0};
    SDL_CopyGPUTextureToTexture(copy, &source, &destination, 1, 1, 1, false);
    SDL_EndGPUCopyPass(copy);
}

void acquire() {
    buffer = SDL_AcquireGPUCommandBuffer(device());
    if (!buffer) displayError("acquire command buffer");
    retainCanvas();
}

// The swapchain can change size or disappear while the game is drawing.
void presentCanvas() {
    SDL_GPUTexture* output{};
    uint32_t w{}, h{};
    if (!SDL_WaitAndAcquireGPUSwapchainTexture(buffer, claimed, &output, &w, &h))
        displayError("acquire swapchain texture");
    if (!output) return;
    SDL_GPUBlitInfo blit{};
    blit.source = {target, 0, 0, 0, 0, targetWidth, targetHeight};
    blit.destination = {output, 0, 0, 0, 0, w, h};
    blit.load_op = SDL_GPU_LOADOP_DONT_CARE;
    blit.filter = SDL_GPU_FILTER_LINEAR;
    SDL_BlitGPUTexture(buffer, &blit);
}

// Read the actual SDR bytes, including HUD elements drawn before window.finish().
void download(SDL_GPUTransferBuffer* transfer) {
    endFrame();
    const SDL_GPUTextureRegion source{target, 0, 0, 0, 0, 0, targetWidth, targetHeight, 1};
    const SDL_GPUTextureTransferInfo destination{transfer, 0, 0, 0};
    auto* pass = SDL_BeginGPUCopyPass(buffer);
    if (!pass) displayError("begin screenshot copy");
    SDL_DownloadFromGPUTexture(pass, &source, &destination);
    SDL_EndGPUCopyPass(pass);
    auto* fence = SDL_SubmitGPUCommandBufferAndAcquireFence(std::exchange(buffer, nullptr));
    if (!fence) displayError("submit screenshot copy");
    const bool ready = SDL_WaitForGPUFences(device(), true, &fence, 1);
    SDL_ReleaseGPUFence(device(), fence);
    if (!ready) displayError("wait for screenshot");
    acquire();
}

// The postprocess tests compare uncompressed pixels. SDL handles UTF-8 filenames on Windows.
bool save(const std::string& path, void* pixels, Uint32 bytes) {
    if (path.ends_with(".raw")) return SDL_SaveFile(path.c_str(), pixels, bytes);
    const Image image{pixels, static_cast<int>(targetWidth), static_cast<int>(targetHeight), 1,
                      PIXELFORMAT_UNCOMPRESSED_R8G8B8A8};
    if (!path.ends_with(".png")) return ExportImage(image, path.c_str());
    int size{};
    auto* png = ExportImageToMemory(image, ".png", &size);
    if (!png) return false;
    const bool written = SDL_SaveFile(path.c_str(), png, size);
    MemFree(png);
    return written;
}
} // namespace

SDL_GPUCommandBuffer* commands() {
    return buffer;
}

SDL_GPUTexture* canvas() {
    return target;
}

void claimWindow(SDL_Window* window) {
    if (!SDL_ClaimWindowForGPUDevice(device(), window)) displayError("claim window");
    claimed = window;
    for (auto mode : {SDL_GPU_PRESENTMODE_MAILBOX, SDL_GPU_PRESENTMODE_IMMEDIATE}) {
        if (!SDL_WindowSupportsGPUPresentMode(device(), window, mode)) continue;
        if (!SDL_SetGPUSwapchainParameters(device(), window, SDL_GPU_SWAPCHAINCOMPOSITION_SDR, mode))
            displayError("configure SDR presentation");
        break;
    }
}

void beginDrawing() {
    if (!device() || buffer)
        throw std::logic_error("window.begin requires an open window and no active frame");
    resizeTarget();
    acquire();
}

// Start finished passes while the CPU records the next ones. Commands on this queue stay ordered.
void submitPasses() {
    endFrame();
    if (!SDL_SubmitGPUCommandBuffer(std::exchange(buffer, nullptr))) displayError("submit scene passes");
    acquire();
}

void finishDrawing(bool present) {
    if (!buffer) throw std::logic_error("window.finish requires window.begin");
    endFrame();
    if (present && claimed) presentCanvas();
    if (!SDL_SubmitGPUCommandBuffer(std::exchange(buffer, nullptr))) displayError("submit frame");
}

static bool readPixels(const auto& consume) {
    if (!buffer) return false;
    const uint64_t bytes = uint64_t{targetWidth} * targetHeight * 4;
    if (bytes > std::numeric_limits<Uint32>::max()) return false;
    const SDL_GPUTransferBufferCreateInfo info{SDL_GPU_TRANSFERBUFFERUSAGE_DOWNLOAD, Uint32(bytes), 0};
    const auto release = [](SDL_GPUTransferBuffer* value) { SDL_ReleaseGPUTransferBuffer(device(), value); };
    std::unique_ptr<SDL_GPUTransferBuffer, decltype(release)> transfer(
        SDL_CreateGPUTransferBuffer(device(), &info), release);
    if (!transfer) displayError("allocate screenshot buffer");
    download(transfer.get());
    auto* pixels = SDL_MapGPUTransferBuffer(device(), transfer.get(), false);
    if (!pixels) displayError("map screenshot buffer");
    const bool written = consume(static_cast<uint8_t*>(pixels), info.size);
    SDL_UnmapGPUTransferBuffer(device(), transfer.get());
    return written;
}

bool screenshot(const std::string& path) {
    return readPixels([&](void* pixels, Uint32 bytes) { return save(path, pixels, bytes); });
}

static photo::Frame copyFrame() {
    if (uint64_t{targetWidth} * targetHeight > 40'000'000) return {};
    photo::Frame frame{static_cast<int>(targetWidth), static_cast<int>(targetHeight), {}};
    frame.pixels.resize(size_t(targetWidth) * targetHeight * 4);
    if (!readPixels([&](const uint8_t* pixels, Uint32 bytes) {
            SDL_memcpy(frame.pixels.data(), pixels, bytes);
            return true;
        })) return {};
    return frame;
}

void releaseTargets() {
    if (buffer) {
        abandonFrame();
        SDL_CancelGPUCommandBuffer(std::exchange(buffer, nullptr));
    }
    SDL_WaitForGPUIdle(device());
    shutdown();
    if (marker) SDL_ReleaseGPUTexture(device(), std::exchange(marker, nullptr));
    if (target) SDL_ReleaseGPUTexture(device(), std::exchange(target, nullptr));
    if (claimed) SDL_ReleaseWindowFromGPUDevice(device(), std::exchange(claimed, nullptr));
}
} // namespace rpc::gpu

namespace rpc::photo {
namespace {
gpu::Atlas preview{};
}

Frame read() {
    return gpu::copyFrame();
}

bool prepare(const unsigned char* pixels, int width, int height) {
    preview = gpu::makeAtlas(width, height, pixels);
    return preview != 0;
}

void draw(float x, float y, float w, float h) {
    const gpu::Ink a{{x, y, 0}, {0, 0}, WHITE}, b{{x + w, y, 0}, {1, 0}, WHITE},
        c{{x + w, y + h, 0}, {1, 1}, WHITE}, d{{x, y + h, 0}, {0, 1}, WHITE};
    const gpu::Ink triangles[]{a, b, c, a, c, d};
    gpu::paint(triangles, preview, false, false);
}

void clear() {
    gpu::freeAtlas(std::exchange(preview, 0));
}
} // namespace rpc::photo
