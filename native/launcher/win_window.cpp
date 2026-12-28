#include <algorithm>
#include <cmath>

#include "win_canvas.hpp"
#include <windowsx.h>

namespace launcher {
namespace {
struct Window {
    Artwork& images;
    Panel panel;

    void point(HWND win, int x, int y) {
        RECT rect{};
        GetClientRect(win, &rect);
        if (rect.right && rect.bottom) panel.point(float(x), float(y), float(rect.right), float(rect.bottom));
    }

    void refresh(HWND win) {
        if (panel.dirty) {
            InvalidateRect(win, nullptr, FALSE);
            panel.dirty = false;
        }
    }

    LRESULT handle(HWND win, UINT message, WPARAM key, LPARAM arg) {
        switch (message) {
        case WM_TIMER:
            if (!panel.poll())
                DestroyWindow(win);
            else
                refresh(win);
            return 0;
        case WM_DPICHANGED: {
            const auto* r = reinterpret_cast<const RECT*>(arg);
            SetWindowPos(win, nullptr, r->left, r->top, r->right - r->left, r->bottom - r->top,
                         SWP_NOZORDER | SWP_NOACTIVATE);
            return 0;
        }
        case WM_MOUSEMOVE: {
            point(win, GET_X_LPARAM(arg), GET_Y_LPARAM(arg));
            TRACKMOUSEEVENT track{sizeof(track), TME_LEAVE, win, 0};
            TrackMouseEvent(&track);
            SetCursor(LoadCursorW(nullptr, panel.hover ? IDC_HAND : IDC_ARROW));
            refresh(win);
            return 0;
        }
        case WM_MOUSELEAVE:
            point(win, -1, -1);
            refresh(win);
            return 0;
        case WM_LBUTTONDOWN:
            point(win, GET_X_LPARAM(arg), GET_Y_LPARAM(arg));
            if (panel.hover && !panel.activate())
                DestroyWindow(win);
            else
                refresh(win);
            return 0;
        case WM_KEYDOWN:
            if ((key == VK_RETURN || key == VK_SPACE) && !(arg & (1L << 30))) {
                if (!panel.activate())
                    DestroyWindow(win);
                else
                    refresh(win);
            }
            return 0;
        case WM_PAINT: {
            PAINTSTRUCT paint{};
            const auto dc = BeginPaint(win, &paint);
            RECT rect{};
            GetClientRect(win, &rect);
            images.present(dc, rect.right, rect.bottom, panel);
            EndPaint(win, &paint);
            return 0;
        }
        case WM_DESTROY:
            PostQuitMessage(0);
            return 0;
        default:
            return DefWindowProcW(win, message, key, arg);
        }
    }
};

LRESULT CALLBACK dispatch(HWND win, UINT message, WPARAM key, LPARAM arg) {
    if (message == WM_NCCREATE) {
        const auto* create = reinterpret_cast<CREATESTRUCTW*>(arg);
        SetWindowLongPtrW(win, GWLP_USERDATA, reinterpret_cast<LONG_PTR>(create->lpCreateParams));
    }
    auto* window = reinterpret_cast<Window*>(GetWindowLongPtrW(win, GWLP_USERDATA));
    return window ? window->handle(win, message, key, arg) : DefWindowProcW(win, message, key, arg);
}

int window(Artwork& art) {
    WNDCLASSW type{};
    type.lpfnWndProc = dispatch;
    type.hInstance = GetModuleHandleW(nullptr);
    type.hIcon = LoadIconW(type.hInstance, L"GLFW_ICON");
    type.hCursor = LoadCursorW(nullptr, IDC_ARROW);
    type.lpszClassName = L"RoleplayCityLauncher";
    if (!RegisterClassW(&type)) return 1;
    constexpr DWORD style = WS_CAPTION | WS_SYSMENU | WS_MINIMIZEBOX;
    const auto dpi = GetDpiForSystem();
    RECT screen{};
    if (!SystemParametersInfoW(SPI_GETWORKAREA, 0, &screen, 0)) return 1;
    const auto sw = screen.right - screen.left, sh = screen.bottom - screen.top;
    const double scale = (std::min)({dpi / 96.0, (sw - 32) / double(width), (sh - 100) / double(height)});
    if (scale <= 0) return 1;
    RECT r{0, 0, std::lround(width * scale), std::lround(height * scale)};
    if (!AdjustWindowRectExForDpi(&r, style, FALSE, 0, dpi)) return 1;
    const auto w = r.right - r.left, h = r.bottom - r.top;
    Window app{art, {}};
    HWND win = CreateWindowExW(0, type.lpszClassName, L"RoleplayCity", style, screen.left + (sw - w) / 2,
                               screen.top + (sh - h) / 2, w, h, nullptr, nullptr, type.hInstance, &app);
    if (!win || !SetTimer(win, 1, 33, nullptr)) return 1;
    ShowWindow(win, SW_SHOW);
    MSG event{};
    while (GetMessageW(&event, nullptr, 0, 0) > 0) {
        TranslateMessage(&event);
        DispatchMessageW(&event);
    }
    return event.message == WM_QUIT ? 0 : 1;
}
} // namespace

int run(const std::filesystem::path& preview, bool check) {
    SetProcessDpiAwarenessContext(DPI_AWARENESS_CONTEXT_PER_MONITOR_AWARE_V2);
    Gdiplus::GdiplusStartupInput startup;
    ULONG_PTR token{};
    if (Gdiplus::GdiplusStartup(&token, &startup, nullptr) != Gdiplus::Ok) return 1;
    int result = 2;
    {
        Artwork art;
        if (art.loaded()) {
            if (check)
                result = 0;
            else if (preview.empty())
                result = window(art);
            else
                result = previewFrames(preview, [&](const Status& state,
                                                    const auto& file) { return art.save(state, file); })
                             ? 0
                             : 1;
        }
    }
    Gdiplus::GdiplusShutdown(token);
    return result;
}
} // namespace launcher
