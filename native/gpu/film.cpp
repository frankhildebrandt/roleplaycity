#include "film.hpp"
#include "pipelines.hpp"

#include <cstddef>

namespace rpc::gpu {
void Film::setup() {
    scene.reset();
    w = h = 0;
    print(displayFormat);
    bloom.setup();
    shafts.setup();
    occlusion.setup();
    bounce.setup();
    memory.setup();
    iris.setup();
    linear = clampSampler(SDL_GPU_FILTER_LINEAR);
    nearest = clampSampler(SDL_GPU_FILTER_NEAREST);
}

void Film::print(SDL_GPUTextureFormat format) {
    press = ScreenPass("film.fs", format);
}

// The textures depend on the chosen effects, so the next frame creates them again.
void Film::configure(const FilmSettings& next) {
    if (settings == next) return;
    settings = next;
    w = h = 0;
}

// The efficient renderer needs none of these textures, so release them when it takes over.
void Film::resize(Uint32 width, Uint32 height) {
    if (!settings.hdr) width = height = 0;
    if (width && w == width && h == height) return;
    scene.reset();
    bloom.resize(0, 0);
    shafts.resize(0, 0);
    occlusion.resize(0, 0);
    bounce.resize(0, 0);
    memory.resize(0, 0);
    iris.prepare(width && settings.iris);
    w = h = 0;
    if (!width) return;
    scene = screenTexture(width, height, lightFormat);
    if (settings.bloom) bloom.resize(width, height, settings.fineBloom);
    if (settings.shafts || settings.skyline) shafts.resize(width, height, settings.fineShafts);
    if (settings.occlusion) occlusion.resize(width, height);
    if (settings.bounce) bounce.resize(width, height);
    if (settings.mirrors) memory.resize(width, height);
    w = width;
    h = height;
}

// An effect that is off or has nothing to add reads the scene instead, and its strength stays zero.
void Film::develop(SDL_GPUTexture* output, const PostCamera& camera, const Sight& sight,
                   const Contacts& contacts, float seconds) {
    Draw draw;
    const auto& seen = sight.surfaces;
    static_assert(offsetof(Draw, bloom) == 36 && offsetof(Draw, depth) == 40 && offsetof(Draw, cones) == 48 &&
                  offsetof(Draw, occlusion) == 52 && offsetof(Draw, bounce) == 56 && offsetof(Draw, adapts) == 60 && sizeof(Draw) == 64);
    if (settings.grading) draw.grade = look.grade;
    SDL_GPUTexture* glow = scene.get();
    if (settings.bloom) {
        glow = bloom.spread(scene.get(), look.glow.threshold);
        draw.bloom = look.glow.strength;
    }
    auto* cones = settings.shafts || settings.skyline ? shafts.draw(sight) : nullptr;
    auto* open = settings.occlusion ? occlusion.draw(camera, seen.depth, contacts) : nullptr;
    auto* near = settings.bounce ? bounce.draw(camera, scene.get(), seen) : nullptr;
    // Studios and menus have no camera in the world and keep their light.
    auto* pupil = settings.iris && seen.depth ? iris.adapt(scene.get(), sight.frame, seconds) : nullptr;
    draw.depth = sight.rays.depth;
    draw.cones = cones != nullptr;
    draw.occlusion = open != nullptr;
    draw.bounce = near != nullptr;
    draw.adapts = pupil != nullptr;
    auto* depth = cones || open || near ? seen.depth : scene.get();
    const SDL_GPUTextureSamplerBinding inputs[]{{scene.get(), linear.get()},
                                                {glow, linear.get()},
                                                {cones ? cones : scene.get(), nearest.get()},
                                                {depth, nearest.get()},
                                                {open ? open : scene.get(), nearest.get()},
                                                {near ? near : scene.get(), nearest.get()},
                                                {near ? seen.albedo : scene.get(), nearest.get()},
                                                {pupil ? pupil : scene.get(), nearest.get()}};
    const std::span<const std::byte> uniforms[]{uniform(draw)};
    press.draw(output, inputs, uniforms);
    memory.record(camera, scene.get(), seen);
}
} // namespace rpc::gpu
