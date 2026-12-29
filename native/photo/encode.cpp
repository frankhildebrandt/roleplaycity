#include "photo.hpp"

#include <SDL3/SDL.h>
#include <external/stb_image_resize2.h>
#include <external/stb_image_write.h>

#include <algorithm>
#include <cerrno>
#include <cmath>
#include <cstdio>
#if defined(_WIN32)
#include <filesystem>
#endif
#include <utility>

namespace {
using rpc::photo::Frame;
constexpr int previewWidth = 1920, previewHeight = 1080;

// Exclusive creation protects another running client's shots, even on the same millisecond.
std::pair<std::FILE*, std::string> createFile(int width) {
    std::string directory;
    if (const auto* destination = SDL_getenv("RPC_PHOTO_DIRECTORY"); destination && *destination)
        directory = destination;
    else if (const auto* pictures = SDL_GetUserFolder(SDL_FOLDER_PICTURES))
        directory = std::string(pictures) + "RoleplayCity";
    if (directory.empty() || !SDL_CreateDirectory(directory.c_str())) return {};
    SDL_Time time{};
    SDL_DateTime date{};
    if (!SDL_GetCurrentTime(&time) || !SDL_TimeToDateTime(time, &date, true)) return {};
    for (int i = 0; i < 100; ++i) {
        char name[96];
        std::snprintf(name, sizeof(name), "Lindenholm-%04d%02d%02d-%02d%02d%02d-%03d-%02d-%d.png",
                      date.year, date.month, date.day, date.hour, date.minute, date.second,
                      date.nanosecond / 1000000, i, width);
        auto path = directory + "/" + name;
#ifdef _WIN32
        const std::filesystem::path destination{std::u8string(path.begin(), path.end())};
        auto* file = _wfopen(destination.c_str(), L"wbx");
#else
        auto* file = std::fopen(path.c_str(), "wbx");
#endif
        if (file) return {file, path};
        if (errno != EEXIST) break;
    }
    return {};
}

// The canvas may contain non-opaque alpha from light passes. Only SDR color belongs on disk.
void toRGB(Frame& frame) {
    auto* out = frame.pixels.data();
    for (size_t i = 0; i < frame.pixels.size(); i += 4) {
        *out++ = frame.pixels[i];
        *out++ = frame.pixels[i + 1];
        *out++ = frame.pixels[i + 2];
    }
    frame.pixels.resize(size_t(frame.width) * frame.height * 3);
}

// Full-window shots keep their aspect in the share copy. The finder uses a centre crop
// on the OpenGL reference path. Metal and Vulkan already provide the exact 16:9 frame.
Frame resize(const Frame& input, int w, int h, bool fit) {
    Frame result{w, h, std::vector<uint8_t>(size_t(w) * h * 3)};
    int sw = input.width, sh = input.height, dw = w, dh = h;
    if (fit) {
        const double scale = std::min(double(w) / sw, double(h) / sh);
        dw = std::clamp(int(std::lround(sw * scale)), 1, w);
        dh = std::clamp(int(std::lround(sh * scale)), 1, h);
    } else {
        sw = std::min(input.width, std::max(1, sh * w / h));
        sh = std::min(input.height, std::max(1, input.width * h / w));
    }
    const auto* src = input.pixels.data() + ((input.height - sh) / 2 * input.width + (input.width - sw) / 2) * 3;
    auto* dst = result.pixels.data() + ((h - dh) / 2 * w + (w - dw) / 2) * 3;
    if (!stbir_resize_uint8_srgb(src, sw, sh, input.width * 3, dst, dw, dh, w * 3, STBIR_RGB)) return {};
    return result;
}

std::string shareCopy(const Frame& input) {
    auto small = resize(input, previewWidth, previewHeight, true);
    if (small.pixels.empty()) return {};
    auto append = [](void* buffer, void* data, int length) {
        static_cast<std::string*>(buffer)->append(static_cast<const char*>(data), length);
    };
    for (int quality : {92, 87, 80, 72, 60}) {
        std::string jpeg;
        if (!stbi_write_jpg_to_func(append, &jpeg, small.width, small.height, 3, small.pixels.data(), quality))
            return {};
        if (jpeg.size() <= 1536 * 1024) return jpeg;
    }
    return {};
}
} // namespace

rpc::photo::Print rpc::photo::encode(Frame frame, int outputWidth) {
    toRGB(frame);
    if (outputWidth && (frame.width != outputWidth || frame.height != outputWidth * 9 / 16)) {
        frame = resize(frame, outputWidth, outputWidth * 9 / 16, false);
        if (frame.pixels.empty()) return {};
    }
    auto [file, path] = createFile(frame.width);
    if (!file) return {};
    const auto write = [](void* out, void* data, int n) {
        std::fwrite(data, 1, n, static_cast<std::FILE*>(out));
    };
    const bool saved = stbi_write_png_to_func(write, file, frame.width, frame.height, 3, frame.pixels.data(),
                                              frame.width * 3) && !std::ferror(file);
    if (std::fclose(file) != 0 || !saved) {
        SDL_RemovePath(path.c_str());
        return {};
    }
    return {frame.width, frame.height, std::move(path), shareCopy(frame)};
}
