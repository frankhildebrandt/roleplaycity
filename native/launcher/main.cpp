#include "status.hpp"
#include "view.hpp"
#include "../app-icons/icon.hpp"
#include "../graphics/window_format.hpp"

#include <rlgl.h>

#include <algorithm>
#include <array>
#include <csignal>
#include <filesystem>
#include <string_view>

namespace launcher {
namespace {
// The controller sets the asset root. Support a directly launched helper in a packaged build as well.
void locateAssets() {
    if (FileExists(View::backdrop)) return;
    if (!ChangeDirectory(GetApplicationDirectory())) return;
#ifdef __APPLE__
    if (!FileExists(View::backdrop)) ChangeDirectory("../Resources");
#endif
}

// Decode the packaged artwork on build hosts without a graphics context.
bool checkAssets() {
    for (const auto* path : {View::backdrop, View::icon}) {
        const auto image = LoadImage(path);
        if (!IsImageValid(image)) return false;
        UnloadImage(image);
    }
    return true;
}

// GLFW uses logical window dimensions on macOS, but physical pixels on Windows.
void fitWindow() {
    const int monitor = GetCurrentMonitor();
#ifdef _WIN32
    const float scale = GetWindowScaleDPI().x;
#else
    const float scale = 1;
#endif
    const int screenWidth = GetMonitorWidth(monitor), screenHeight = GetMonitorHeight(monitor);
    const float zoom =
        std::min((screenWidth - 32 * scale) / View::width, (screenHeight - 100 * scale) / View::height);
    if (zoom <= 0 || zoom >= scale) return;
    const auto origin = GetMonitorPosition(monitor);
    const int width = static_cast<int>(View::width * zoom), height = static_cast<int>(View::height * zoom);
    SetWindowSize(width, height);
    SetWindowPosition(static_cast<int>(origin.x) + (screenWidth - width) / 2,
                      static_cast<int>(origin.y) + (screenHeight - height) / 2);
}

bool overButton() {
    const auto cursor = GetMousePosition();
    return CheckCollisionPointRec({cursor.x * View::width / std::max(GetScreenWidth(), 1),
                                   cursor.y * View::height / std::max(GetScreenHeight(), 1)},
                                  View::button);
}

bool preview(const View& view, const std::string& prefix) {
    SetTargetFPS(30);
    constexpr std::array samples{
        "login\t0\tDu brauchst eine Mitgliedschaft auf dem Discord-Server von RoleplayCity.",
        "auth\t0\tBestätige die Anmeldung im Browser und kehre dann hierher zurück.",
        "download\t63.2\tSpieldaten werden geladen · 86,2 MB von 136,4 MB",
        "ready\t100\tDie Spieldaten sind aktuell. Viel Spaß auf der Insel!",
        "playing\t100\tDeine Verbindung zum Server ist aktiv.",
        "error\t0\tDie Verbindung zum Server wurde unterbrochen. Versuche es in einem Moment erneut.",
    };
    for (const std::string_view line : samples) {
        Status state;
        if (!state.read(line)) return false;
        BeginDrawing();
        view.draw(state, false);
        rlDrawRenderBatchActive();
        const auto image = LoadImageFromScreen();
        EndDrawing();
        const auto path = prefix + "-" + std::string(line.substr(0, line.find('\t'))) + ".png";
        const bool saved = IsImageValid(image) && ExportImage(image, path.c_str());
        UnloadImage(image);
        if (!saved || GetFrameTime() <= 0) return false;
    }
    return true;
}

void run(const View& view) {
    Channel input;
    Status state;
    bool pointing = false;
    SetExitKey(KEY_NULL);
    while (!WindowShouldClose()) {
        if (!input.poll(state)) return;
        const auto action = state.action();
        const bool hover = action && overButton();
        if (hover != pointing) {
            SetMouseCursor(hover ? MOUSE_CURSOR_POINTING_HAND : MOUSE_CURSOR_DEFAULT);
            pointing = hover;
        }
        if (action && ((hover && IsMouseButtonPressed(MOUSE_BUTTON_LEFT)) || IsKeyPressed(KEY_ENTER) ||
                       IsKeyPressed(KEY_KP_ENTER) || IsKeyPressed(KEY_SPACE))) {
            if (!Channel::send(action)) return;
            if (state.phase == Phase::ready)
                state = {Phase::playing, 1, "Lindenholm wird gestartet …"};
            else
                state = {Phase::auth, 0, "Einen Moment …"};
        }
        BeginDrawing();
        view.draw(state, hover);
        EndDrawing();
        SetTargetFPS(state.phase == Phase::playing || IsWindowMinimized() ? 5 : 30);
    }
    Channel::send("quit");
}
} // namespace
} // namespace launcher

int main(int argc, char** argv) {
    if (argc == 2 && std::string_view(argv[1]) == "--check") {
        SetTraceLogLevel(LOG_WARNING);
        return launcher::checkAssets() ? 0 : 1;
    }
    const bool screenshots = argc == 3 && std::string_view(argv[1]) == "--preview";
    if (argc != 1 && !screenshots) return 2;
#ifndef _WIN32
    std::signal(SIGPIPE, SIG_IGN);
#endif
    SetTraceLogLevel(screenshots ? LOG_INFO : LOG_NONE);
    const auto format = rpc::windowFormat();
    if (screenshots && format == rpc::WindowFormat::unavailable) return 77;
    const auto samples = format == rpc::WindowFormat::msaa4 ? FLAG_MSAA_4X_HINT : 0;
    SetConfigFlags(samples | FLAG_WINDOW_HIGHDPI | FLAG_WINDOW_ALWAYS_RUN |
                   (screenshots ? FLAG_WINDOW_HIDDEN : 0));
    const auto output = screenshots ? std::filesystem::absolute(argv[2]).string() : std::string{};
    InitWindow(launcher::View::width, launcher::View::height, "RoleplayCity");
    if (!IsWindowReady()) return 1;
    launcher::locateAssets();
    if (!screenshots) {
        launcher::fitWindow();
        rpc::setApplicationIcon();
    }
    int result = 0;
    {
        const launcher::View view;
        if (!view.loaded())
            result = 1;
        else if (screenshots)
            result = launcher::preview(view, output) ? 0 : 1;
        else
            launcher::run(view);
    }
    CloseWindow();
    return result;
}
