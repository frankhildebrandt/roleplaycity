#include "postprocess.hpp"
#include "display.hpp"
#include "pipelines.hpp"

#include <SDL3/SDL_log.h>

#include <algorithm>
#include <cstddef>
#include <stdexcept>
#include <utility>

namespace rpc::gpu {
// Lua still supplies GLSL. SDL loads the matching offline pair through the asset loader.
bool PostProcess::setup(const std::string&) {
    active = false;
    depthMap = nullptr;
    resetHistory();
    color.reset();
    try {
        program = {ScreenPass("post.fs", displayFormat), clampSampler(SDL_GPU_FILTER_LINEAR),
                   clampSampler(SDL_GPU_FILTER_NEAREST)};
        film.setup();
        return true;
    } catch (const std::runtime_error& error) {
        program = {};
        SDL_LogWarn(SDL_LOG_CATEGORY_GPU, "Postprocess: %s, rendering directly", error.what());
        return false;
    }
}

bool PostProcess::resize(Uint32 w, Uint32 h) {
    const bool sized = color && targetWidth == w && targetHeight == h;
    if (!sized) resetHistory();
    try {
        film.resize(w, h);
        if (!sized) color = screenTexture(w, h, displayFormat);
    } catch (const std::runtime_error& error) {
        color.reset();
        SDL_LogWarn(SDL_LOG_CATEGORY_GPU, "Postprocess: %s", error.what());
        return false;
    }
    targetWidth = w;
    targetHeight = h;
    return true;
}

bool PostProcess::begin(float motion, float blur, float focus, int quality, float seconds) {
    active = hasCamera = false;
    depthMap = nullptr;
    const auto w = width(), h = height();
    if (!program.lens || !device() || !commands() || !canvas() || !w || !h) {
        resetHistory();
        return false;
    }
    if (!resize(w, h)) return false;
    draw = {};
    draw.lens = {std::clamp(motion, 0.0f, 1.0f), std::clamp(blur, 0.0f, 1.0f), focus};
    contacts.quality = std::clamp(quality, 0, 3);
    draw.rayCount = film.drawsContacts() ? 0 : contacts.quality;
    draw.lightBlur = film.light() != nullptr;
    draw.entranced = altered.has_value();
    draw.trance = std::exchange(altered, {}).value_or(Trance{});
    dt = seconds;
    active = true;
    return true;
}

void PostProcess::camera(Vector3 eye, Vector3 sun, Matrix view, Matrix projection) {
    if (!active) return;
    current = PostCamera(eye, view, projection);
    draw.cameraProjection = MatrixToFloatV(current->projection);
    draw.lightDirection = contacts.light = Vector3Transform(sun, current->rotation);
    hasCamera = true;
    if (draw.lens.x <= 0) {
        resetHistory();
        return;
    }
    if (previous && current->hasMotion(*previous, dt)) {
        draw.lens.x *= std::min(1.5f, 1.0f / (90.0f * dt));
        draw.previousClip = MatrixToFloatV(current->toPreviousClip(*previous));
    } else {
        draw.lens.x = 0;
    }
    previous = current;
}

bool PostProcess::render(SDL_GPUTexture* output, SDL_GPUTexture* depth) const {
    static_assert(sizeof(Draw) == 224 && offsetof(Draw, cameraProjection) == 0 &&
                  offsetof(Draw, previousClip) == 64 && offsetof(Draw, lens) == 128 &&
                  offsetof(Draw, lightDirection) == 144 && offsetof(Draw, rayCount) == 156 &&
                  offsetof(Draw, antialias) == 160 && offsetof(Draw, lightBlur) == 164 &&
                  offsetof(Draw, entranced) == 168 && offsetof(Draw, trance) == 176);
    const SDL_GPUTextureSamplerBinding inputs[]{{color.get(), program.linear.get()},
                                                {depth, program.nearest.get()}};
    const std::span<const std::byte> uniforms[]{uniform(draw)};
    return program.lens.draw(output, inputs, uniforms);
}

// Without a camera there are no light cones, but the picture still has to become display values.
void PostProcess::develop(const Frame& frame, Beams& beams, SDL_GPUTexture* depth) {
    const auto camera = current.value_or(PostCamera({}, MatrixIdentity(), MatrixIdentity()));
    Sight sight{frame, ViewRays(camera), depth, {}, 0};
    const auto clip = MatrixMultiply(camera.rotation, camera.projection);
    const float moisture = std::min(1.0f, frame.weather.z + 0.45f * frame.weather.y);
    sight.count = beams.select(camera.eye, Frustum(clip, DepthRange::reversed), moisture, sight.beams);
    film.develop(color.get(), camera, sight, contacts);
}

// Keep the world and its signs visible if the post pass cannot run. The HUD follows on the canvas.
void PostProcess::finish(const Frame& frame, Beams& beams) {
    if (!active) return;
    active = false;
    auto* depth = std::exchange(depthMap, nullptr);
    auto* command = commands();
    auto* output = canvas();
    if (!command || !output) {
        resetHistory();
        return;
    }
    if (film.light()) develop(frame, beams, hasCamera ? depth : nullptr);
    if (hasCamera && depth && render(output, depth)) return;
    resetHistory();
    SDL_GPUBlitInfo copy{};
    copy.source = {color.get(), 0, 0, 0, 0, targetWidth, targetHeight};
    copy.destination = {output, 0, 0, 0, 0, width(), height()};
    copy.load_op = SDL_GPU_LOADOP_DONT_CARE;
    copy.filter = SDL_GPU_FILTER_NEAREST;
    SDL_BlitGPUTexture(command, &copy);
}
} // namespace rpc::gpu
