#include "modules.hpp"
#include "photo/photo.hpp"
#include "window_format.hpp"
#include "../app-icons/icon.hpp"

#include <raylib.h>
#include <rlgl.h>
#include <sol/sol.hpp>

#include <array>
#include <cmath>
#include <stdexcept>
#include <tuple>

namespace {
// GLFW positions and sizes windows in points on macOS and physical pixels on Windows.
Vector2 windowScale() {
#if defined(_WIN32)
    return GetWindowScaleDPI();
#else
    return {1, 1};
#endif
}

void resizeWindow(int width, int height) {
    const auto scale = windowScale();
    SetWindowSize(std::lround(width * scale.x), std::lround(height * scale.y));
}

void moveWindow(float x, float y) {
    const auto scale = windowScale();
    SetWindowPosition(std::lround(x * scale.x), std::lround(y * scale.y));
}

void openWindow(int width, int height, const std::string& title, bool hidden) {
    SetTraceLogLevel(LOG_WARNING);
    const auto samples = rpc::windowFormat() == rpc::WindowFormat::msaa4 ? FLAG_MSAA_4X_HINT : 0;
    SetConfigFlags(samples | FLAG_WINDOW_HIGHDPI | FLAG_WINDOW_RESIZABLE | FLAG_WINDOW_ALWAYS_RUN |
                   (hidden ? FLAG_WINDOW_HIDDEN : 0));
    InitWindow(width, height, title.c_str());
    if (!IsWindowReady()) throw std::runtime_error("Could not open a 3D window");
    if (!hidden) rpc::setApplicationIcon();
    SetExitKey(KEY_NULL);
    const auto scale = windowScale();
    SetWindowMinSize(std::lround(560 * scale.x), std::lround(420 * scale.y));
}

bool screenshot(const std::string& path) {
    rlDrawRenderBatchActive();
    auto image = LoadImageFromScreen();
    const bool saved = ExportImage(image, path.c_str());
    UnloadImage(image);
    return saved;
}
} // namespace

void rpc::closeWindow() {
    photo::close();
    if (IsWindowReady()) CloseWindow();
}

void rpc::bindWindow(sol::state& lua) {
    photo::bind(lua);
    auto window = lua.create_named_table("window");
    window.set_function("open", &openWindow);
    window.set_function("title", &SetWindowTitle);
    window.set_function("closing", &WindowShouldClose);
    window.set_function("focused", &IsWindowFocused);
    window.set_function("visible",
                        [] { return IsWindowReady() && !IsWindowHidden() && !IsWindowMinimized(); });
    window.set_function("fps", &GetFPS);
    window.set_function("limit", &SetTargetFPS);
    window.set_function("size", [] { return std::pair{GetScreenWidth(), GetScreenHeight()}; });
    window.set_function("renderSize", [] { return std::pair{GetRenderWidth(), GetRenderHeight()}; });
    // Benchmark only. Wait for submitted GPU work without reading or encoding a screenshot.
    window.set_function("syncGPU", [] {
        static auto finish = reinterpret_cast<void (*)()>(rlGetProcAddress("glFinish"));
        if (finish) finish();
        return finish != nullptr;
    });
    window.set_function("monitor", [] {
        const auto monitor = GetCurrentMonitor();
        const auto origin = GetMonitorPosition(monitor);
        const auto scale = windowScale();
        return std::tuple{origin.x / scale.x, origin.y / scale.y, GetMonitorWidth(monitor) / scale.x,
                          GetMonitorHeight(monitor) / scale.y};
    });
    window.set_function("resize", &resizeWindow);
    window.set_function("minimum", [](int w, int h) {
        const auto scale = windowScale();
        SetWindowMinSize(std::lround(w * scale.x), std::lround(h * scale.y));
    });
    window.set_function("copy", &SetClipboardText);
    window.set_function("move", &moveWindow);
    window.set_function("begin", &BeginDrawing);
    window.set_function("finish", &EndDrawing);
    window.set_function("screenshot", &screenshot);
    window.set_function("headroom", [] { return 1.0f; });

    auto input = lua.create_named_table("input");
    input.set_function("down", &IsKeyDown);
    input.set_function("pressed", &IsKeyPressed);
    input.set_function("repeated", &IsKeyPressedRepeat);
    input.set_function("codepoint", &GetCharPressed);
    input.set_function("mouse", &IsMouseButtonDown);
    input.set_function("clicked", &IsMouseButtonPressed);
    input.set_function("position", [] {
        const auto cursor = GetMousePosition();
        return std::pair{cursor.x, cursor.y};
    });
    input.set_function("delta", [] {
        const auto delta = GetMouseDelta();
        return std::pair{delta.x, delta.y};
    });
    input.set_function("wheel", &GetMouseWheelMove);
    input.set_function("command", [] {
        return IsKeyDown(KEY_LEFT_CONTROL) || IsKeyDown(KEY_RIGHT_CONTROL) || IsKeyDown(KEY_LEFT_SUPER) ||
               IsKeyDown(KEY_RIGHT_SUPER);
    });
    input.set_function("capture", [](bool enabled) { enabled ? DisableCursor() : EnableCursor(); });
    lua.create_named_table("key", "left", KEY_LEFT, "right", KEY_RIGHT, "up", KEY_UP, "down", KEY_DOWN,
                           "ctrl", KEY_LEFT_CONTROL, "shift", KEY_LEFT_SHIFT, "tab", KEY_TAB, "f1", KEY_F1, "enter", KEY_ENTER, "space",
                           KEY_SPACE, "escape", KEY_ESCAPE, "delete", KEY_DELETE, "backspace", KEY_BACKSPACE,
                           "f2", KEY_F2, "f3", KEY_F3, "f4", KEY_F4, "f5", KEY_F5, "f6", KEY_F6, "f7", KEY_F7, "f8", KEY_F8, "f9", KEY_F9,
                           "f12", KEY_F12);
}

namespace rpc::photo {
namespace {
std::array<Texture2D, size_t(Slot::count)> textures{};
}

Frame read() {
    rlDrawRenderBatchActive();
    auto image = LoadImageFromScreen();
    if (!IsImageValid(image)) return {};
    ImageFormat(&image, PIXELFORMAT_UNCOMPRESSED_R8G8B8A8);
    const auto* bytes = static_cast<const uint8_t*>(image.data);
    Frame frame{image.width, image.height, {bytes, bytes + size_t(image.width) * image.height * 4}};
    UnloadImage(image);
    return frame;
}

bool prepare(Slot slot, const Frame& image) {
    clear(slot);
    auto& texture = textures[size_t(slot)];
    texture = LoadTextureFromImage({const_cast<uint8_t*>(image.pixels.data()), image.width, image.height, 1,
                                    PIXELFORMAT_UNCOMPRESSED_R8G8B8A8});
    if (prepared(slot)) SetTextureFilter(texture, TEXTURE_FILTER_BILINEAR);
    return prepared(slot);
}

bool prepared(Slot slot) {
    return IsTextureValid(textures[size_t(slot)]);
}

void draw(Slot slot, float x, float y, float w, float h, float top, float bottom) {
    const auto& texture = textures[size_t(slot)];
    const float height = float(texture.height);
    DrawTexturePro(texture, {0, top * height, float(texture.width), (bottom - top) * height}, {x, y, w, h}, {}, 0,
                   WHITE);
}

void clear(Slot slot) {
    if (prepared(slot)) UnloadTexture(textures[size_t(slot)]);
    textures[size_t(slot)] = {};
}
} // namespace rpc::photo
