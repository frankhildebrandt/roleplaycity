#include "billows.hpp"
#include "pipelines.hpp"
#include "swapchain.hpp"

#include <raymath.h>

#include <algorithm>
#include <cmath>

namespace rpc::gpu {
void Billows::show(bool wanted) {
    if (wanted == bool(strip)) return;
    finished = 0;
    if (wanted) march = ScreenPass("billows.fs", lightFormat);
    strip = wanted ? screenTexture(size, size / strips, lightFormat) : nullptr;
    for (auto& sky : ring)
        sky.texture = wanted ? screenTexture(size, size, lightFormat) : nullptr;
}

namespace {
// A flash is over long before the picture is complete. The shader adds it when it looks the clouds up.
Frame withoutFlash(Frame frame) {
    frame.storm.z = 0;
    return frame;
}
} // namespace

// The strips of one picture belong together, so all of them see the same moment.
void Billows::drawStrip(const SDL_GPUTextureSamplerBinding& noise) {
    const Uint32 height = size / strips, top = drawn * height;
    const Vector4 part{0, float(top), float(size), 0};
    const std::span<const std::byte> uniforms[]{uniform(sky(2).frame), uniform(part)};
    if (!march.draw(strip.get(), {&noise, 1}, uniforms)) return;
    auto* pass = SDL_BeginGPUCopyPass(commands());
    if (!pass) return;
    const SDL_GPUTextureLocation source{strip.get(), 0, 0, 0, 0, 0}, target{sky(2).texture.get(), 0, 0, 0, top, 0};
    SDL_CopyGPUTextureToTexture(pass, &source, &target, size, height, 1, false);
    SDL_EndGPUCopyPass(pass);
    ++drawn;
}

// The picture in work becomes the newer one, and the oldest one is free for the next moment.
void Billows::turn(const Frame& next) {
    ++first;
    finished = std::min(finished + 1, 2);
    drawn = 0;
    sky(2).frame = withoutFlash(next);
}

// Nothing in the sky changes this much from one frame to the next, unless somebody sets the clock or travels.
bool Billows::leaps(const Frame& frame) const {
    const auto far = [](Vector4 a, Vector4 b) {
        return Vector3Distance({a.x, a.y, a.z}, {b.x, b.y, b.z}) > 0.1f;
    };
    return std::abs(frame.time - last.time) > 5 || Vector3Distance(frame.eye, last.eye) > 200 ||
           far(frame.skySun, last.skySun) || far(frame.moon, last.moon) || far(frame.weather, last.weather);
}

void Billows::advance(const Frame& frame, const SDL_GPUTextureSamplerBinding& noise) {
    if (!strip) return;
    const bool leapt = leaps(frame);
    last = frame;
    if (!finished || leapt) {
        finished = 0;
        drawn = 0;
        sky(2).frame = withoutFlash(frame);
        for (Uint32 i = 1; i < strips; ++i)
            drawStrip(noise);
    }
    drawStrip(noise);
    if (drawn == strips) turn(frame);
}

void Billows::publish(Frame& frame) const {
    const float newer = finished == 2 ? float(drawn) / strips : 1.0f;
    const auto view = [](const Sky& sky, float share) {
        return Vector4{sky.frame.eye.x, sky.frame.eye.z, sky.frame.time, share};
    };
    frame.billowView = {};
    if (finished) frame.billowView = {view(sky(0), 1 - newer), view(sky(1), newer)};
}
} // namespace rpc::gpu
