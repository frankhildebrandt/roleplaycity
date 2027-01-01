#include "swapchain.hpp"
#include "canvas.hpp"
#include "photo/photo.hpp"
#include "display.hpp"
#include "pipelines.hpp"

#include <SDL3/SDL.h>
#include <raylib.h>

#include <array>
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
HighRange range;
SDL_GPUPresentMode mode = SDL_GPU_PRESENTMODE_VSYNC;
SDL_GPUSwapchainComposition composition = SDL_GPU_SWAPCHAINCOMPOSITION_SDR;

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

bool compose(SDL_GPUSwapchainComposition next) {
    if (!SDL_SetGPUSwapchainParameters(device(), claimed, next, mode)) return false;
    composition = next;
    return true;
}

// Follow the window to another display and the player's choice. An ordinary display keeps the ordinary output.
void fitDisplay() {
    if (!claimed) return;
    range.measure(claimed);
    const bool bright = composition == SDL_GPU_SWAPCHAINCOMPOSITION_HDR_EXTENDED_LINEAR;
    if (bright == range.active()) return;
    try {
        range.prepare();
        if (compose(bright ? SDL_GPU_SWAPCHAINCOMPOSITION_SDR : SDL_GPU_SWAPCHAINCOMPOSITION_HDR_EXTENDED_LINEAR)) return;
        SDL_LogWarn(SDL_LOG_CATEGORY_GPU, "HDR output: %s", SDL_GetError());
    } catch (const std::runtime_error& error) {
        SDL_LogWarn(SDL_LOG_CATEGORY_GPU, "HDR output: %s", error.what());
    }
    range.refuse();
    if (!compose(SDL_GPU_SWAPCHAINCOMPOSITION_SDR)) displayError("configure SDR presentation");
}

// The swapchain can change size or disappear while the game is drawing.
void presentCanvas(bool photoPreview) {
    SDL_GPUTexture* output{};
    uint32_t w{}, h{};
    if (!SDL_WaitAndAcquireGPUSwapchainTexture(buffer, claimed, &output, &w, &h))
        displayError("acquire swapchain texture");
    if (!output) return;
    if (!photoPreview && composition == SDL_GPU_SWAPCHAINCOMPOSITION_HDR_EXTENDED_LINEAR &&
        range.draw(output, target))
        return;
    SDL_GPUBlitInfo blit{};
    blit.source = {target, 0, 0, 0, 0, targetWidth, targetHeight};
    blit.destination = {output, 0, 0, 0, 0, w, h};
    blit.load_op = SDL_GPU_LOADOP_DONT_CARE;
    if (photoPreview) {
        // Keep the 16:9 exposure in the same frame as the finder on taller and wider screens.
        const uint32_t dw = w * 9 > h * 16 ? h * 16 / 9 : w;
        const uint32_t dh = w * 9 > h * 16 ? h : w * 9 / 16;
        blit.destination = {output, 0, 0, (w - dw) / 2, (h - dh) / 2, dw, dh};
        blit.load_op = SDL_GPU_LOADOP_CLEAR;
        blit.clear_color = {0, 0, 0, 1};
    }
    blit.filter = SDL_GPU_FILTER_LINEAR;
    SDL_BlitGPUTexture(buffer, &blit);
}

// Read the actual bytes, including HUD elements drawn before window.finish().
void download(SDL_GPUTransferBuffer* transfer, SDL_GPUTexture* picture, Extent size) {
    const SDL_GPUTextureRegion source{picture, 0, 0, 0, 0, 0, size.w, size.h, 1};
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

// Alpha marks light beyond white on the canvas. A saved picture is opaque.
void cover(uint8_t* pixels, Uint32 bytes) {
    for (Uint32 i = 3; i < bytes; i += 4) pixels[i] = 255;
}

// The postprocess tests compare uncompressed pixels. SDL handles UTF-8 filenames on Windows.
bool save(const std::string& path, uint8_t* pixels, Uint32 bytes) {
    if (path.ends_with(".raw") || path.ends_with(".light")) return SDL_SaveFile(path.c_str(), pixels, bytes);
    cover(pixels, bytes);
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
    for (auto quick : {SDL_GPU_PRESENTMODE_MAILBOX, SDL_GPU_PRESENTMODE_IMMEDIATE}) {
        if (!SDL_WindowSupportsGPUPresentMode(device(), window, quick)) continue;
        mode = quick;
        if (!compose(SDL_GPU_SWAPCHAINCOMPOSITION_SDR)) displayError("configure SDR presentation");
        break;
    }
}

void beginDrawing() {
    if (!device() || buffer)
        throw std::logic_error("window.begin requires an open window and no active frame");
    fitDisplay();
    range.mark(false);
    resizeTarget();
    acquire();
}

HighRange& highRange() {
    return range;
}

// Start finished passes while the CPU records the next ones. Commands on this queue stay ordered.
void submitPasses() {
    endFrame();
    if (!SDL_SubmitGPUCommandBuffer(std::exchange(buffer, nullptr))) displayError("submit scene passes");
    acquire();
}

void finishDrawing(bool present, bool photoPreview) {
    if (!buffer) throw std::logic_error("window.finish requires window.begin");
    endFrame();
    if (present && claimed) presentCanvas(photoPreview);
    if (!SDL_SubmitGPUCommandBuffer(std::exchange(buffer, nullptr))) displayError("submit frame");
}

static bool readPixels(const auto& consume, SDL_GPUTexture* picture, Uint32 pixelBytes, Extent size) {
    if (!buffer) return false;
    const uint64_t bytes = uint64_t{size.w} * size.h * pixelBytes;
    if (bytes > std::numeric_limits<Uint32>::max()) return false;
    const SDL_GPUTransferBufferCreateInfo info{SDL_GPU_TRANSFERBUFFERUSAGE_DOWNLOAD, Uint32(bytes), 0};
    const auto release = [](SDL_GPUTransferBuffer* value) { SDL_ReleaseGPUTransferBuffer(device(), value); };
    std::unique_ptr<SDL_GPUTransferBuffer, decltype(release)> transfer(
        SDL_CreateGPUTransferBuffer(device(), &info), release);
    if (!transfer) displayError("allocate screenshot buffer");
    download(transfer.get(), picture, size);
    auto* pixels = SDL_MapGPUTransferBuffer(device(), transfer.get(), false);
    if (!pixels) displayError("map screenshot buffer");
    const bool written = consume(static_cast<uint8_t*>(pixels), info.size);
    SDL_UnmapGPUTransferBuffer(device(), transfer.get());
    return written;
}

Vector4 readPixel(SDL_GPUTexture* picture) {
    Vector4 value{};
    readPixels([&](const uint8_t* pixels, Uint32 bytes) { return SDL_memcpy(&value, pixels, bytes) != nullptr; }, picture,
               sizeof(value), {1, 1});
    return value;
}

bool screenshot(const std::string& path) {
    if (!buffer) return false;
    endFrame();
    const auto keep = [&](uint8_t* pixels, Uint32 bytes) { return save(path, pixels, bytes); };
    if (!path.ends_with(".light")) return readPixels(keep, target, 4, {targetWidth, targetHeight});
    range.prepare();
    const auto light = screenTexture(targetWidth, targetHeight, lightFormat);
    return range.draw(light.get(), target) && readPixels(keep, light.get(), 8, {targetWidth, targetHeight});
}

static photo::Frame copyFrame() {
    if (uint64_t{targetWidth} * targetHeight > 40'000'000) return {};
    photo::Frame frame{static_cast<int>(targetWidth), static_cast<int>(targetHeight), {}};
    frame.pixels.resize(size_t(targetWidth) * targetHeight * 4);
    if (!buffer) return {};
    endFrame();
    const auto copy = [&](uint8_t* pixels, Uint32 bytes) {
        cover(pixels, bytes);
        SDL_memcpy(frame.pixels.data(), pixels, bytes);
        return true;
    };
    if (!readPixels(copy, target, 4, {targetWidth, targetHeight})) return {};
    return frame;
}

void releaseTargets() {
    if (buffer) {
        abandonFrame();
        SDL_CancelGPUCommandBuffer(std::exchange(buffer, nullptr));
    }
    SDL_WaitForGPUIdle(device());
    shutdown();
    range.release();
    composition = SDL_GPU_SWAPCHAINCOMPOSITION_SDR;
    if (marker) SDL_ReleaseGPUTexture(device(), std::exchange(marker, nullptr));
    if (target) SDL_ReleaseGPUTexture(device(), std::exchange(target, nullptr));
    if (claimed) SDL_ReleaseWindowFromGPUDevice(device(), std::exchange(claimed, nullptr));
}
} // namespace rpc::gpu

namespace rpc::photo {
namespace {
std::array<gpu::Atlas, size_t(Slot::count)> textures{};
}

Frame read() {
    return gpu::copyFrame();
}

bool prepare(Slot slot, const Frame& image) {
    clear(slot);
    textures[size_t(slot)] = gpu::makeAtlas(image.width, image.height, image.pixels.data());
    return prepared(slot);
}

bool prepared(Slot slot) {
    return textures[size_t(slot)] != 0;
}

void draw(Slot slot, float x, float y, float w, float h, float top, float bottom) {
    const gpu::Ink a{{x, y, 0}, {0, top}, WHITE}, b{{x + w, y, 0}, {1, top}, WHITE},
        c{{x + w, y + h, 0}, {1, bottom}, WHITE}, d{{x, y + h, 0}, {0, bottom}, WHITE};
    const gpu::Ink triangles[]{a, b, c, a, c, d};
    gpu::paint(triangles, textures[size_t(slot)], false, false);
}

void clear(Slot slot) {
    gpu::freeAtlas(std::exchange(textures[size_t(slot)], 0));
}
} // namespace rpc::photo
