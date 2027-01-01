#include "postprocess.hpp"
#include "display.hpp"
#include "pipelines.hpp"
#include "prepare.hpp"
#include "swapchain.hpp"

#include <SDL3/SDL_log.h>

#include <algorithm>
#include <cmath>
#include <cstddef>
#include <stdexcept>
#include <utility>

namespace rpc::gpu {
namespace {
Uint32 scaled(Uint32 pixels, float scale) {
    return std::max(1u, Uint32(std::lround(float(pixels) * scale)));
}

void blit(SDL_GPUTexture* picture, Extent size, SDL_GPUTexture* output) {
    SDL_GPUBlitInfo copy{};
    copy.source = {picture, 0, 0, 0, 0, size.w, size.h};
    copy.destination = {output, 0, 0, 0, 0, width(), height()};
    copy.load_op = SDL_GPU_LOADOP_DONT_CARE;
    copy.filter = SDL_GPU_FILTER_LINEAR;
    SDL_BlitGPUTexture(commands(), &copy);
}
} // namespace

// Lua still supplies GLSL. SDL loads the matching offline pair through the asset loader.
bool PostProcess::setup(const std::string&, const std::function<void()>& redraw) {
    active = false;
    scenery = {};
    resetHistory();
    color.reset();
    try {
        prepare(redraw, [&] {
            program = {ScreenPass("post.fs", displayFormat), ScreenPass("still.fs", displayFormat), clampSampler(SDL_GPU_FILTER_LINEAR),
                       clampSampler(SDL_GPU_FILTER_NEAREST)};
            film.setup();
            bokeh.setup();
            temporal.setup();
            smaa.compile();
        });
        smaa.uploadTables();
        tones = displayFormat;
        return true;
    } catch (const std::runtime_error& error) {
        program = {};
        SDL_LogWarn(SDL_LOG_CATEGORY_GPU, "Postprocess: %s, rendering directly", error.what());
        return false;
    }
}

void PostProcess::print(SDL_GPUTextureFormat format) {
    if (tones == format) return;
    color.reset();
    film.print(format);
    bokeh.print(format);
    smaa.print(format);
    tones = format;
}

// The film and the edge filter work at the size of the scene. Only collected frames already have the one of the canvas.
bool PostProcess::resize(Extent wanted, bool blurred) {
    const auto format = highRange().active() ? lightFormat : displayFormat;
    const bool sized = color && size == wanted && tones == format;
    if (!sized) resetHistory();
    try {
        print(format);
        const auto [w, h] = wanted;
        film.resize(w, h);
        bokeh.resize(blurred ? w : 0, blurred ? h : 0);
        const bool shaped = edges == Antialias::smaa, collects = edges == Antialias::taa;
        smaa.resize(shaped ? w : 0, shaped ? h : 0);
        temporal.resize(collects ? width() : 0, collects ? height() : 0);
        if (!sized) color = screenTexture(w, h, tones);
    } catch (const std::runtime_error& error) {
        color.reset();
        SDL_LogWarn(SDL_LOG_CATEGORY_GPU, "Postprocess: %s", error.what());
        return false;
    }
    size = wanted;
    return true;
}

bool PostProcess::begin(float motion, float blur, float focus, int quality, float seconds) {
    active = hasCamera = false;
    scenery = {};
    radius = std::exchange(opened, 0.0f);
    order = std::exchange(ordered, {});
    if (!order) darkroom.close();
    const Extent wanted{scaled(width(), scale), scaled(height(), scale)};
    if (!program.lens || !device() || !commands() || !canvas() || !width() || !height()) {
        resetHistory();
        return false;
    }
    if (!resize(wanted, blur > 0)) return false;
    draw = {};
    draw.lens = {std::clamp(motion, 0.0f, 1.0f), std::clamp(blur, 0.0f, 1.0f), focus};
    contacts.quality = std::clamp(quality, 0, 3);
    draw.rayCount = film.drawsContacts() ? 0 : contacts.quality;
    if (edges == Antialias::fxaa) draw.edges = Edges::filter;
    if (edges == Antialias::taa) draw.edges = Edges::sharpen;
    draw.lightBlur = film.light() != nullptr;
    draw.glowing = tones == lightFormat;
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
        resetShutter();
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

void PostProcess::warm(const Frame& frame) {
    const auto columns = std::exchange(rising, {});
    if (!hasCamera || (frame.heat.x <= 0 && columns.empty())) return;
    const ViewRays rays(*current);
    draw.right = rays.right;
    draw.up = rays.up;
    draw.forward = rays.forward;
    draw.heat = frame.heat.x;
    draw.eyeAbove = frame.eye.y - frame.heat.y;
    draw.phase = std::fmod(frame.time, 20 * PI);
    for (const auto& air : columns) draw.rising.add(air, frame.eye, *current);
}

bool PostProcess::render(SDL_GPUTexture* output, SDL_GPUTexture* picture, const Surfaces& seen) const {
    static_assert(sizeof(Draw) == 544 && offsetof(Draw, cameraProjection) == 0 &&
                  offsetof(Draw, previousClip) == 64 && offsetof(Draw, lens) == 128 &&
                  offsetof(Draw, lightDirection) == 144 && offsetof(Draw, rayCount) == 156 &&
                  offsetof(Draw, edges) == 160 && offsetof(Draw, lightBlur) == 164 &&
                  offsetof(Draw, entranced) == 168 && offsetof(Draw, glowing) == 172 && offsetof(Draw, trance) == 176 &&
                  offsetof(Draw, right) == 224 && offsetof(Draw, phase) == 268 && offsetof(Draw, rising) == 272);
    const SDL_GPUTextureSamplerBinding inputs[]{{picture, program.linear.get()},
                                                {seen.depth, program.nearest.get()}};
    const std::span<const std::byte> uniforms[]{uniform(draw)};
    return (draw.still() ? program.still : program.lens).draw(output, inputs, uniforms);
}

SDL_GPUTexture* PostProcess::focused(const Surfaces& seen) {
    if (!hasCamera || draw.lens.y <= 0) return color.get();
    return bokeh.draw(color.get(), seen,
                      {ViewRays(*current).depth, std::max(draw.lens.z, 0.1f), draw.lens.y, edges == Antialias::taa, radius});
}

SDL_GPUTexture* PostProcess::sheet() {
    if (!order) return canvas();
    try {
        return darkroom.open({width(), height()});
    } catch (const std::runtime_error& error) {
        SDL_LogWarn(SDL_LOG_CATEGORY_GPU, "Darkroom: %s", error.what());
        order.reset();
        return canvas();
    }
}

// Nothing may stay black if the darkroom fails, so the plain frame takes its place.
void PostProcess::show(SDL_GPUTexture* written, const Surfaces& seen) {
    if (!order) return;
    constexpr float sharp = 0.000625f;
    const auto scale = hasCamera ? ViewRays(*current).depth : Vector2{};
    auto proof = order->proof;
    if (!seen.depth || !hasCamera || radius <= 0) proof.peaking = 0;
    try {
        if (darkroom.develop(canvas(), order->plate, proof,
                             {seen.depth, scale, std::max(draw.lens.z, 0.1f), radius / sharp, draw.glowing})) return;
    } catch (const std::runtime_error& error) {
        SDL_LogWarn(SDL_LOG_CATEGORY_GPU, "Darkroom: %s", error.what());
    }
    blit(written, {width(), height()}, canvas());
}

SDL_GPUTexture* PostProcess::smoothed(SDL_GPUTexture* picture, const Surfaces& seen) {
    if (edges == Antialias::taa && hasCamera) return temporal.draw({picture, seen.motion, seen.depth});
    return smaa.draw(picture);
}

// Without a camera there are no light cones, but the picture still has to become display values.
void PostProcess::develop(const Frame& frame, Beams& beams, const Skyline& skyline, const Surfaces& seen) {
    const auto camera = current.value_or(PostCamera({}, MatrixIdentity(), MatrixIdentity()));
    Sight sight{frame, ViewRays(camera), seen, {}, 0, {}};
    const auto clip = MatrixMultiply(camera.rotation, camera.projection);
    const float moisture = std::min(1.0f, frame.weather.z + 0.45f * frame.weather.y);
    sight.count = beams.select(camera.eye, Frustum(clip, DepthRange::reversed), moisture, sight.beams);
    if (frame.skySun.w > 0) sight.quarters = skyline.glow(camera.eye);
    film.develop(color.get(), camera, sight, contacts, dt);
}

// Keep the world and its signs visible if the post pass cannot run. The HUD follows on the canvas.
void PostProcess::finish(const Frame& frame, Beams& beams, const Skyline& skyline) {
    if (!active) return;
    active = false;
    const auto seen = std::exchange(scenery, {});
    auto* command = commands();
    if (!command || !canvas()) {
        resetHistory();
        return;
    }
    warm(frame);
    if (film.light()) develop(frame, beams, skyline, hasCamera ? seen : Surfaces{});
    if (hasCamera) rangefinder.measure(seen.depth, ViewRays(*current).depth);
    auto* sharp = focused(seen);
    auto* picture = smoothed(sharp, seen);
    auto* output = sheet();
    if (hasCamera && seen.depth && render(output, picture, seen)) {
        highRange().mark(draw.glowing);
        show(output, seen);
        return;
    }
    resetHistory();
    blit(picture, picture == sharp ? size : Extent{width(), height()}, output);
    show(output, {});
}
} // namespace rpc::gpu
