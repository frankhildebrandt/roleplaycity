#include "display.hpp"
#include "display_window.hpp"
#include "input.hpp"
#include "swapchain.hpp"
#include "app-icons/icon.hpp"
#include "modules.hpp"
#include "photo/photo.hpp"

#include <SDL3/SDL.h>
#include <raylib.h>
#include <sol/sol.hpp>

#include <cmath>
#include <cstdlib>
#include <stdexcept>
#include <string>
#include <utility>

namespace {
using namespace rpc::gpu;

#if defined(__APPLE__) && !defined(RPC_TEST_VULKAN)
constexpr auto driver = "metal";
constexpr auto shaders = SDL_GPU_SHADERFORMAT_MSL;
constexpr auto surface = SDL_WINDOW_METAL;
#else
constexpr auto driver = "vulkan";
constexpr auto shaders = SDL_GPU_SHADERFORMAT_SPIRV;
constexpr auto surface = SDL_WINDOW_VULKAN;
#endif

// Check the linked SDL build without opening a window or requiring a GPU on CI.
const char* compiledBackend() {
    const int count = SDL_GetNumGPUDrivers();
    for (int i = 0; i < count; ++i) {
        if (SDL_strcmp(SDL_GetGPUDriver(i), driver) == 0) return driver;
    }
    throw std::runtime_error(std::string("SDL3 was built without the required GPU driver: ") + driver);
}

struct Display {
    DisplayWindow screen;
    SDL_GPUDevice* device{};
    bool initialized{}, hidden{}, closing{}, firstFrame{}, photoPreview{};
    int limit{}, fps{}, frames{};
    uint32_t photoWidth{};
    Uint64 deadline{}, sample{};
} display;

// Keep network and voice updates running in the background without busy-waiting.
void pace() {
    int limit = display.limit;
    if (!display.hidden && !display.screen.focused()) {
        const int background = display.screen.visible() ? 30 : 15;
        if (limit <= 0 || limit > background) limit = background;
    }
    const auto now = SDL_GetTicksNS();
    if (limit > 0) display.deadline += SDL_NS_PER_SECOND / limit;
    if (limit > 0 && now < display.deadline)
        SDL_DelayNS(display.deadline - now);
    else
        display.deadline = now;
    ++display.frames;
    const auto finished = SDL_GetTicksNS();
    const auto elapsed = finished - display.sample;
    if (elapsed >= SDL_NS_PER_SECOND / 2) {
        display.fps = static_cast<int>(std::lround(display.frames * double(SDL_NS_PER_SECOND) / elapsed));
        display.frames = 0;
        display.sample = finished;
    }
}

void icon() {
#ifndef __APPLE__
    auto image = LoadImage("assets/roleplaycity.png");
    if (!IsImageValid(image)) return;
    ImageFormat(&image, PIXELFORMAT_UNCOMPRESSED_R8G8B8A8);
    auto* rgba =
        SDL_CreateSurfaceFrom(image.width, image.height, SDL_PIXELFORMAT_RGBA32, image.data, image.width * 4);
    if (rgba) {
        SDL_SetWindowIcon(display.screen.get(), rgba);
        SDL_DestroySurface(rgba);
    }
    UnloadImage(image);
#else
    rpc::setApplicationIcon();
#endif
}

// Apple's shader compiler crashes on world.fs when MoltenVK passes textures in argument buffers. Only the Vulkan test
// build on macOS needs this, a value from the shell wins. macOS copies the environment as SDL starts, so call it before.
void prepareTestDriver() {
#if defined(__APPLE__) && defined(RPC_TEST_VULKAN)
    setenv("MVK_CONFIG_USE_METAL_ARGUMENT_BUFFERS", "0", 0);
#endif
}

void openWindow(int w, int h, const std::string& title, bool hidden) {
    if (display.initialized) throw std::logic_error("The game window is already open");
    prepareTestDriver();
    SetTraceLogLevel(LOG_WARNING);
    SDL_SetHint(SDL_HINT_MAC_BACKGROUND_APP, hidden ? "1" : "0");
    SDL_SetHint(SDL_HINT_VIDEO_ALLOW_SCREENSAVER, "1");
#if defined(__APPLE__) && defined(SDL_HINT_MAC_PRESS_AND_HOLD)
    SDL_SetHint(SDL_HINT_MAC_PRESS_AND_HOLD, "0");
#endif
    if (!SDL_InitSubSystem(SDL_INIT_VIDEO)) displayError("initialize SDL video");
    display.initialized = true;
    display.hidden = hidden;
    try {
        const auto flags = surface | SDL_WINDOW_RESIZABLE | SDL_WINDOW_HIGH_PIXEL_DENSITY | SDL_WINDOW_HIDDEN;
        display.screen.create(w, h, title.c_str(), flags);
        display.device = SDL_CreateGPUDevice(shaders, false, driver);
        if (!display.device) displayError("create GPU device");
        const auto* selected = SDL_GetGPUDeviceDriver(device());
        if (!selected || SDL_strcmp(selected, driver) != 0)
            throw std::runtime_error(std::string("SDL did not select the required GPU driver ") + driver);
        if (!hidden) {
            claimWindow(display.screen.get());
            icon();
            display.firstFrame = true;
        }
        resetInput(display.screen.get());
        display.closing = pollInput(display.screen.scale);
        display.deadline = display.sample = SDL_GetTicksNS();
    } catch (...) {
        rpc::closeWindow();
        throw;
    }
}

// Stream on the main thread while the GPU renders, before waiting for the frame limiter.
void finish(sol::optional<sol::protected_function> afterSubmit) {
    // Keep driver startup and the empty swapchain behind the launcher until we have content.
    if (display.firstFrame) {
        if (!SDL_ShowWindow(display.screen.get())) displayError("show game window");
        display.firstFrame = false;
    }
    finishDrawing((!display.photoWidth || display.photoPreview) && display.screen.visible(),
                  display.photoPreview);
    if (afterSubmit) {
        auto result = (*afterSubmit)();
        if (!result.valid()) throw result.get<sol::error>();
    }
    pace();
    if (pollInput(display.screen.scale)) display.closing = true;
    display.screen.measure();
}
} // namespace

namespace rpc::gpu {
void displayError(const char* operation) {
    throw std::runtime_error(std::string("SDL3 ") + driver + " failed to " + operation + ": " +
                             SDL_GetError());
}

SDL_GPUDevice* device() {
    return display.device;
}

uint32_t width() {
    return display.photoWidth ? display.photoWidth : display.screen.pixelsWide;
}

uint32_t height() {
    return display.photoWidth ? display.photoWidth * 9 / 16 : display.screen.pixelsHigh;
}

int logicalWidth() {
    return display.photoWidth ? static_cast<int>(display.photoWidth) : display.screen.width;
}

int logicalHeight() {
    return display.photoWidth ? static_cast<int>(display.photoWidth * 9 / 16) : display.screen.height;
}
} // namespace rpc::gpu

void rpc::closeWindow() {
    if (!display.initialized) return;
    photo::close();
    gpu::resetInput(nullptr);
    if (display.device) {
        gpu::releaseTargets();
        SDL_DestroyGPUDevice(display.device);
    }
    display = {};
    SDL_QuitSubSystem(SDL_INIT_VIDEO);
}

void rpc::bindWindow(sol::state& lua) {
    auto window = lua.create_named_table("window");
    window.set_function("open", &openWindow);
    window.set_function("title", [](const char* title) { SDL_SetWindowTitle(display.screen.get(), title); });
    window.set_function("compiledBackend", &compiledBackend);
    window.set_function("backend",
                        [] { return display.device ? SDL_GetGPUDeviceDriver(display.device) : ""; });
    window.set_function("closing", [] { return !display.screen.get() || display.closing; });
    window.set_function("focused", &gpu::DisplayWindow::focused, &display.screen);
    window.set_function("visible", &gpu::DisplayWindow::visible, &display.screen);
    window.set_function("fps", [] { return display.fps; });
    window.set_function("limit", [](int fps) { display.limit = fps; });
    window.set_function("size", [] { return std::pair{gpu::logicalWidth(), gpu::logicalHeight()}; });
    window.set_function("renderSize", [] { return std::pair{gpu::width(), gpu::height()}; });
    window.set_function("syncGPU", [] { return display.device && SDL_WaitForGPUIdle(display.device); });
    window.set_function("monitor", &gpu::DisplayWindow::monitor, &display.screen);
    window.set_function("resize", &gpu::DisplayWindow::resize, &display.screen);
    window.set_function("minimum", &gpu::DisplayWindow::minimum, &display.screen);
    window.set_function("copy", [](const char* text) { SDL_SetClipboardText(text); });
    window.set_function("move", &gpu::DisplayWindow::move, &display.screen);
    window.set_function("begin", [] {
        display.screen.measure();
        gpu::beginDrawing();
    });
    window.set_function("finish", &finish);
    window.set_function("screenshot", &gpu::screenshot);
    window.set_function("headroom", [] { return gpu::highRange().brightest(); });
    window.set_function("pretendHeadroom", [](float brightest) { gpu::highRange().pretend(brightest); });
    photo::bind(lua);
    window.set_function("photoTarget", [](int w, sol::optional<bool> preview) {
        if (gpu::commands() || (w != 0 && w != 1920 && w != 2560 && w != 3840)) return false;
        display.photoWidth = static_cast<uint32_t>(w);
        display.photoPreview = w != 0 && preview.value_or(false);
        return true;
    });
    gpu::bindInput(lua);
}
