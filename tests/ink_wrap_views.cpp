// Optional visual check using the raylib adapter's trilinear texture filtering.
#include "ink_wrap_rays.hpp"
#include <rlgl.h>
#include <cstdio>

namespace {
using namespace fixture;
constexpr int width = 218, height = 246, columns = 6, rows = 6, gap = 8, label = 120;
constexpr Color backdrop{30, 34, 41, 255};

void draw(const Probe& site, Texture texture, Vector3 eye, float span) {
    Camera camera{site.origin + eye, site.origin, Vector3Negate(site.down), span, CAMERA_ORTHOGRAPHIC};
    BeginMode3D(camera);
    rlSetTexture(texture.id);
    rlBegin(RL_TRIANGLES);
    const auto light = Vector3Normalize(eye - site.down * 0.6f - Vector3CrossProduct(eye, site.down) * 0.45f);
    for (int id = site.first; id < site.end; ++id) {
        const auto position = center(site.map, id);
        if (position.x * site.origin.x < 0) continue;
        const auto p = position - site.origin;
        if (std::abs(Vector3DotProduct(p, site.down)) > span * 0.65f ||
            Vector3Length(Vector3CrossProduct(p, site.down)) > span * 0.57f)
            continue;
        for (int index : site.map.faces[id].corners) {
            const auto& point = site.map.points[index];
            const auto shade =
                uint8_t(152 + 103 * std::clamp(Vector3DotProduct(point.normal, light), 0.0f, 1.0f));
            rlColor4ub(shade, shade, shade, 255);
            rlTexCoord2f(point.uv.x, point.uv.y);
            rlVertex3f(point.position.x, point.position.y, point.position.z);
        }
    }
    rlEnd();
    rlSetTexture(0);
    EndMode3D();
}

Texture ink(const std::string& page) {
    auto pixels = render(page, {228, 163, 120, 255});
    auto texture = LoadTextureFromImage({pixels.data(), side, side, 1, PIXELFORMAT_UNCOMPRESSED_R8G8B8A8});
    GenTextureMipmaps(&texture);
    SetTextureFilter(texture, TEXTURE_FILTER_TRILINEAR);
    check(texture.mipmaps > 1, "No GPU mipmaps");
    return texture;
}

void views(Image& output, int row, int body, const Probe& site, int id, int mm, float span, int angle,
           const char* part, bool fade = false) {
    constexpr int strengths[]{100, 80, 60, 40, 20, 5};
    auto texture = ink(site.place(body, id, mm, angle));
    auto target = LoadRenderTexture(width, height);
    const auto right = Vector3Normalize(Vector3CrossProduct({0, 0, -1}, site.down));
    const auto front = Vector3CrossProduct(site.down, right);
    const int top = row * (height + gap) + gap;
    for (int i = 0; i < columns; ++i) {
        if (fade && i > 0) {
            UnloadTexture(texture);
            texture = ink(site.place(body, id, mm, angle, 9, strengths[i]));
        }
        const float turn = fade ? 0 : i * 2 * PI / columns;
        BeginTextureMode(target);
        ClearBackground(backdrop);
        draw(site, texture, front * std::cos(turn) + right * std::sin(turn), span);
        EndTextureMode();
        auto shot = LoadImageFromTexture(target.texture);
        check(IsImageValid(shot) && shot.format == PIXELFORMAT_UNCOMPRESSED_R8G8B8A8,
              "Missing render target");
        const auto* rgb = static_cast<Color*>(shot.data);
        const int dark = int(std::count_if(rgb, rgb + width * height, [](Color c) { return c.r < 25; }));
        if (!fade || i == 0) check(dark > 600, "No tattoo visible in this view");
        ImageFlipVertical(&shot);
        const Rectangle from{0, 0, width, height};
        const Rectangle to{float(label + i * (width + gap)), float(top), width, height};
        ImageDraw(&output, shot, from, to, WHITE);
        if (fade) {
            const auto percent = std::to_string(strengths[i]) + " %";
            ImageDrawText(&output, percent.c_str(), int(to.x) + 8, top + 8, 16, RAYWHITE);
        }
        UnloadImage(shot);
    }
    const auto text = "#" + std::to_string(id), size = std::to_string(mm) + " mm";
    ImageDrawText(&output, text.c_str(), 16, top + 81, 30, RAYWHITE);
    ImageDrawText(&output, part, 16, top + 122, 18, LIGHTGRAY);
    ImageDrawText(&output, size.c_str(), 16, top + 148, 18, SKYBLUE);
    UnloadRenderTexture(target);
    UnloadTexture(texture);
}
} // namespace

int main() {
    SetTraceLogLevel(LOG_WARNING);
    SetConfigFlags(FLAG_WINDOW_HIDDEN);
    InitWindow(64, 64, "Lindenholm - Tattoo-Pruefung");
    fixture::check(IsWindowReady(), "No graphics context");
    const auto& a = fixture::surface(1);
    const auto& b = fixture::surface(2);
    auto page =
        GenImageColor(label + (width + gap) * columns, gap + (height + gap) * rows, {15, 17, 22, 255});
    views(page, 0, 1, Probe::limb(a, a.arms[1].bend, a.arms[1].end, 0.60f, true), 69, 148, 0.143f, 0,
          "Unterarm");
    views(page, 1, 2, Probe::limb(b, b.arms[0].root, b.arms[0].bend, 0.62f, true), 236, 178, 0.150f, 93,
          "Oberarm");
    views(page, 2, 1, Probe::limb(a, a.arms[0].bend, a.arms[0].end, 0.53f, true), 240, 182, 0.161f, 43,
          "Unterarm");
    views(page, 3, 2, Probe::limb(b, b.legs[1].root, b.legs[1].bend, 0.66f, false), 238, 241, 0.265f, 284,
          "Bein");
    views(page, 4, 1, Probe::limb(a, a.legs[0].bend, a.legs[0].end, 0.48f, false), 243, 211, 0.218f, 139,
          "Wade");
    views(page, 5, 1, Probe::limb(a, a.arms[1].bend, a.arms[1].end, 0.54f, true), 240, 182, 0.161f, 0,
          "Deckkraft", true);
    fixture::check(ExportImage(page, "build-next-ink-wrap/ansichten.png"), "Failed to write views");
    UnloadImage(page);
    CloseWindow();
    std::puts("PASS raylib adapter | build-next-ink-wrap/ansichten.png");
}
