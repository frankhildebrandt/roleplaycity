#include "modules.hpp"

#include <raylib.h>
#include <rlgl.h>
#include <sol/sol.hpp>

#include <stdexcept>
#include <tuple>

namespace {
void openWindow(int width, int height, const std::string& title, bool hidden) {
    SetTraceLogLevel(LOG_WARNING);
    SetConfigFlags(FLAG_MSAA_4X_HINT | FLAG_WINDOW_RESIZABLE | FLAG_WINDOW_ALWAYS_RUN |
                   (hidden ? FLAG_WINDOW_HIDDEN : 0));
    InitWindow(width, height, title.c_str());
    if (!IsWindowReady()) throw std::runtime_error("Could not open a 3D window");
    SetWindowMinSize(560, 420);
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
    if (IsWindowReady()) CloseWindow();
}

void rpc::bindWindow(sol::state& lua) {
    auto window = lua.create_named_table("window");
    window.set_function("open", &openWindow);
    window.set_function("closing", &WindowShouldClose);
    window.set_function("focused", &IsWindowFocused);
    window.set_function("fps", &GetFPS);
    window.set_function("limit", &SetTargetFPS);
    window.set_function("size", [] { return std::pair{GetScreenWidth(), GetScreenHeight()}; });
    window.set_function("monitor", [] {
        const auto monitor = GetCurrentMonitor();
        const auto origin = GetMonitorPosition(monitor);
        return std::tuple{origin.x, origin.y, GetMonitorWidth(monitor), GetMonitorHeight(monitor)};
    });
    window.set_function("resize", &SetWindowSize);
    window.set_function("move", &SetWindowPosition);
    window.set_function("begin", &BeginDrawing);
    window.set_function("finish", &EndDrawing);
    window.set_function("screenshot", &screenshot);

    auto input = lua.create_named_table("input");
    input.set_function("down", &IsKeyDown);
    input.set_function("pressed", &IsKeyPressed);
    input.set_function("mouse", &IsMouseButtonDown);
    input.set_function("delta", [] {
        const auto delta = GetMouseDelta();
        return std::pair{delta.x, delta.y};
    });
    input.set_function("wheel", &GetMouseWheelMove);
    input.set_function("capture", [](bool enabled) { enabled ? DisableCursor() : EnableCursor(); });
    lua.create_named_table("key", "left", KEY_LEFT, "right", KEY_RIGHT, "up", KEY_UP, "down", KEY_DOWN,
                           "shift", KEY_LEFT_SHIFT, "tab", KEY_TAB, "f1", KEY_F1, "enter", KEY_ENTER, "space",
                           KEY_SPACE);
}
