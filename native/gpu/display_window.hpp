#pragma once

#include "display.hpp"
#include "swapchain.hpp"

#include <cmath>
#include <memory>
#include <tuple>

namespace rpc::gpu {
// Lua uses the same logical coordinates for layout, input and window placement.
class DisplayWindow {
  public:
    void create(int w, int h, const char* title, SDL_WindowFlags flags) {
        const auto initial = SDL_GetDisplayContentScale(SDL_GetPrimaryDisplay());
        if (initial > 0) scale = initial;
        const int sw = units(w), sh = units(h);
        handle.reset(SDL_CreateWindow(title, sw, sh, flags));
        if (!handle) displayError("create window");
        // A window launched minimized may not report a drawable until it is restored.
        width = w;
        height = h;
        pixelsWide = sw;
        pixelsHigh = sh;
        minimum(minWidth, minHeight);
    }

    SDL_Window* get() const { return handle.get(); }
    bool focused() const { return handle && (SDL_GetWindowFlags(get()) & SDL_WINDOW_INPUT_FOCUS); }
    bool visible() const {
        return handle && !(SDL_GetWindowFlags(get()) & (SDL_WINDOW_HIDDEN | SDL_WINDOW_MINIMIZED));
    }

    // Keep active render passes and screenshots on one size, even if a resize arrives mid-frame.
    void measure() {
        if (!handle || commands() || (SDL_GetWindowFlags(get()) & SDL_WINDOW_MINIMIZED)) return;
        const auto density = SDL_GetWindowPixelDensity(get());
        const auto desired = SDL_GetWindowDisplayScale(get());
        if (density > 0 && desired > 0 && scale != desired / density) {
            scale = desired / density;
            applyMinimum(minWidth, minHeight);
        }
        int w, h, pw, ph;
        if (!SDL_GetWindowSize(get(), &w, &h) || !SDL_GetWindowSizeInPixels(get(), &pw, &ph))
            displayError("measure drawable");
        if (w <= 0 || h <= 0 || pw <= 0 || ph <= 0) return;
        width = static_cast<int>(std::lround(w / scale));
        height = static_cast<int>(std::lround(h / scale));
        pixelsWide = pw;
        pixelsHigh = ph;
    }

    void minimum(int w, int h) {
        applyMinimum(w, h);
        minWidth = w;
        minHeight = h;
        measure();
    }

    void resize(int w, int h) {
        if (!SDL_SetWindowSize(get(), units(w), units(h))) displayError("resize window");
        SDL_SyncWindow(get());
        measure();
    }

    void move(float x, float y) {
        // Wayland leaves window placement to the compositor.
        if (SDL_strcmp(SDL_GetCurrentVideoDriver(), "wayland") == 0) return;
        if (!SDL_SetWindowPosition(get(), units(x), units(y))) displayError("move window");
        SDL_SyncWindow(get());
        measure();
    }

    auto monitor() const {
        SDL_Rect bounds;
        if (!SDL_GetDisplayBounds(SDL_GetDisplayForWindow(get()), &bounds)) displayError("query monitor");
        return std::tuple{bounds.x / scale, bounds.y / scale, bounds.w / scale, bounds.h / scale};
    }

    int width{}, height{};
    uint32_t pixelsWide{}, pixelsHigh{};
    float scale{1};

  private:
    int units(float value) const { return static_cast<int>(std::lround(value * scale)); }

    void applyMinimum(int w, int h) {
        if (!SDL_SetWindowMinimumSize(get(), units(w), units(h))) displayError("set minimum size");
    }

    std::unique_ptr<SDL_Window, decltype(&SDL_DestroyWindow)> handle{nullptr, SDL_DestroyWindow};
    int minWidth{560}, minHeight{420};
};
} // namespace rpc::gpu
