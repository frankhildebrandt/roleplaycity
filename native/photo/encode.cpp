#include "develop.hpp"

#include <SDL3/SDL.h>
#include <external/stb_image.h>
#include <external/stb_image_resize2.h>
#include <external/stb_image_write.h>

#include <algorithm>
#include <cerrno>
#include <cmath>
#include <cstdio>
#if defined(_WIN32)
#include <filesystem>
#endif
#include <memory>
#include <utility>

namespace {
using rpc::photo::Frame;
constexpr int previewWidth = 1920, previewHeight = 1080;

// Exclusive creation protects every existing picture. The error number tells why there is no file.
std::FILE* createExclusive(const std::string& path) {
#ifdef _WIN32
    const std::filesystem::path destination{std::u8string(path.begin(), path.end())};
    return _wfopen(destination.c_str(), L"wbx");
#else
    return std::fopen(path.c_str(), "wbx");
#endif
}

// The counter separates another running client's shots, even on the same millisecond.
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
        std::snprintf(name, sizeof(name), "Lindenholm-%04d%02d%02d-%02d%02d%02d-%03d-%02d-%d.png", date.year,
                      date.month, date.day, date.hour, date.minute, date.second, date.nanosecond / 1000000, i,
                      width);
        auto path = directory + "/" + name;
        if (auto* file = createExclusive(path)) return {file, path};
        if (errno != EEXIST) break;
    }
    return {};
}

// "Photo.png" becomes "Photo-suffix.png", then "Photo-suffix-2.png".
std::pair<std::FILE*, std::string> createVersion(const std::string& original, const std::string& suffix) {
    const auto stem = original.substr(0, original.rfind('.')) + "-" + suffix;
    for (int i = 1; i < 100; ++i) {
        auto path = stem + (i > 1 ? "-" + std::to_string(i) : "") + ".png";
        if (auto* file = createExclusive(path)) return {file, path};
        if (errno != EEXIST) break;
    }
    return {};
}

// A file that could not be written completely disappears again.
bool writePng(const Frame& frame, std::FILE* file, const std::string& path) {
    const auto write = [](void* out, void* data, int n) {
        std::fwrite(data, 1, n, static_cast<std::FILE*>(out));
    };
    const bool saved = stbi_write_png_to_func(write, file, frame.width, frame.height, 3, frame.pixels.data(),
                                              frame.width * 3) &&
                       !std::ferror(file);
    if (std::fclose(file) == 0 && saved) return true;
    SDL_RemovePath(path.c_str());
    return false;
}

Frame readPng(const std::string& path) {
    size_t size = 0;
    std::unique_ptr<void, decltype(&SDL_free)> data(SDL_LoadFile(path.c_str(), &size), SDL_free);
    if (!data) return {};
    Frame frame;
    int channels = 0;
    const std::unique_ptr<stbi_uc, decltype(&stbi_image_free)> pixels(
        stbi_load_from_memory(static_cast<const stbi_uc*>(data.get()), int(size), &frame.width, &frame.height,
                              &channels, 3),
        stbi_image_free);
    data.reset();
    if (!pixels) return {};
    frame.pixels.assign(pixels.get(), pixels.get() + size_t(frame.width) * frame.height * 3);
    return frame;
}

std::string encodeJpeg(const Frame& frame) {
    auto append = [](void* buffer, void* data, int length) {
        static_cast<std::string*>(buffer)->append(static_cast<const char*>(data), length);
    };
    for (int quality : {92, 87, 80, 72, 60}) {
        std::string jpeg;
        if (!stbi_write_jpg_to_func(append, &jpeg, frame.width, frame.height, 3, frame.pixels.data(),
                                    quality))
            return {};
        if (jpeg.size() <= 1536 * 1024) return jpeg;
    }
    return {};
}
} // namespace

// The canvas may contain non-opaque alpha from light passes. Only SDR color belongs on disk.
void rpc::photo::toRGB(Frame& frame) {
    auto* out = frame.pixels.data();
    for (size_t i = 0; i < frame.pixels.size(); i += 4) {
        *out++ = frame.pixels[i];
        *out++ = frame.pixels[i + 1];
        *out++ = frame.pixels[i + 2];
    }
    frame.pixels.resize(size_t(frame.width) * frame.height * 3);
}

// The finder uses a centre crop on the OpenGL reference path. Metal and Vulkan already provide the exact
// frame.
rpc::photo::Frame rpc::photo::crop(const Frame& input, int w, int h) {
    Frame result{w, h, std::vector<uint8_t>(size_t(w) * h * 3)};
    const int sw = std::min(input.width, std::max(1, input.height * w / h));
    const int sh = std::min(input.height, std::max(1, input.width * h / w));
    const auto* src =
        input.pixels.data() + (size_t(input.height - sh) / 2 * input.width + (input.width - sw) / 2) * 3;
    if (!stbir_resize_uint8_srgb(src, sw, sh, input.width * 3, result.pixels.data(), w, h, 0, STBIR_RGB))
        return {};
    return result;
}

// Fill the given box as far as the shape of the picture allows.
rpc::photo::Frame rpc::photo::fit(const Frame& input, int w, int h) {
    const double scale = std::min(double(w) / input.width, double(h) / input.height);
    return crop(input, std::clamp(int(std::lround(input.width * scale)), 1, w),
                std::clamp(int(std::lround(input.height * scale)), 1, h));
}

// Full-window shots keep their aspect in the share copy. The visible picture is read back from the JPEG.
rpc::photo::Proof rpc::photo::prove(Frame small, const Recipe& recipe) {
    if (small.pixels.empty()) return {};
    develop(small, recipe, 4);
    Frame page{previewWidth, previewHeight, std::vector<uint8_t>(size_t(previewWidth) * previewHeight * 3)};
    const int left = (page.width - small.width) / 2, top = (page.height - small.height) / 2;
    for (int y = 0; y < small.height; ++y)
        std::copy_n(small.pixels.data() + size_t(y) * small.width * 3, size_t(small.width) * 3,
                    page.pixels.data() + (size_t(y + top) * page.width + left) * 3);
    Proof proof{encodeJpeg(page), {}};
    const std::unique_ptr<stbi_uc, decltype(&stbi_image_free)> pixels(
        stbi_load_from_memory(reinterpret_cast<const stbi_uc*>(proof.jpeg.data()), int(proof.jpeg.size()),
                              &proof.image.width, &proof.image.height, nullptr, 4),
        stbi_image_free);
    if (!pixels) return {};
    proof.image.pixels.assign(pixels.get(), pixels.get() + page.pixels.size() / 3 * 4);
    return proof;
}

rpc::photo::Print rpc::photo::encode(Frame frame, int outputWidth) {
    toRGB(frame);
    if (outputWidth && (frame.width != outputWidth || frame.height != outputWidth * 9 / 16)) {
        frame = crop(frame, outputWidth, outputWidth * 9 / 16);
        if (frame.pixels.empty()) return {};
    }
    auto [file, path] = createFile(frame.width);
    if (!file) return {};
    if (!writePng(frame, file, path)) return {};
    auto small = fit(frame, previewWidth, previewHeight);
    auto proof = prove(small, {});
    return {frame.width, frame.height, std::move(path), std::move(small), std::move(proof)};
}

// Develop the file at full size next to the original. Returns the new path, or nothing on failure.
std::string rpc::photo::keep(const std::string& original, const Recipe& recipe, const std::string& suffix) {
    auto frame = readPng(original);
    if (frame.pixels.empty()) return {};
    develop(frame, recipe, 1);
    auto [file, path] = createVersion(original, suffix);
    return file && writePng(frame, file, path) ? path : std::string{};
}
