#include "smaa.hpp"
#include "display.hpp"
#include "mesh.hpp"
#include "pipelines.hpp"

#include <raylib.h>

#include <memory>
#include <stdexcept>
#include <string>

namespace rpc::gpu {
namespace {
TextureHandle table(const char* path) {
    const auto image = LoadImage(path);
    if (!IsImageValid(image)) throw std::runtime_error(std::string("Missing ") + path);
    const std::unique_ptr<void, decltype(&MemFree)> pixels(image.data, MemFree);
    return TextureHandle(uploadTexture(image, false));
}
} // namespace

void Smaa::compile() {
    resize(0, 0);
    find = ScreenPass("smaa_edges.fs", SDL_GPU_TEXTUREFORMAT_R8G8_UNORM);
    weigh = ScreenPass("smaa_weights.fs", SDL_GPU_TEXTUREFORMAT_R8G8B8A8_UNORM);
    print(displayFormat);
    linear = clampSampler(SDL_GPU_FILTER_LINEAR);
}

void Smaa::uploadTables() {
    area = table("assets/smaa/area.png");
    search = table("assets/smaa/search.png");
}

void Smaa::print(SDL_GPUTextureFormat format) {
    resize(0, 0);
    blend = ScreenPass("smaa_blend.fs", format);
    tones = format;
}

void Smaa::resize(Uint32 width, Uint32 height) {
    if (w == width && h == height) return;
    edges.reset();
    weights.reset();
    smooth.reset();
    w = h = 0;
    if (!width) return;
    edges = screenTexture(width, height, SDL_GPU_TEXTUREFORMAT_R8G8_UNORM);
    weights = screenTexture(width, height, SDL_GPU_TEXTUREFORMAT_R8G8B8A8_UNORM);
    smooth = screenTexture(width, height, tones);
    w = width;
    h = height;
}

SDL_GPUTexture* Smaa::draw(SDL_GPUTexture* picture) const {
    if (!smooth) return picture;
    const Vector4 metrics{1.0f / float(w), 1.0f / float(h), float(w), float(h)};
    const std::span<const std::byte> uniforms[]{uniform(metrics)};
    const auto from = [&](SDL_GPUTexture* texture) { return SDL_GPUTextureSamplerBinding{texture, linear.get()}; };
    const SDL_GPUTextureSamplerBinding seen[]{from(picture)};
    const SDL_GPUTextureSamplerBinding shapes[]{from(edges.get()), from(area.get()), from(search.get())};
    const SDL_GPUTextureSamplerBinding shares[]{from(picture), from(weights.get())};
    const bool done = find.draw(edges.get(), seen, uniforms) && weigh.draw(weights.get(), shapes, uniforms) &&
                      blend.draw(smooth.get(), shares, uniforms);
    return done ? smooth.get() : picture;
}
} // namespace rpc::gpu
