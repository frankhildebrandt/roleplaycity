#include "recorder.hpp"
#include "graphics/creases.hpp"
#include <cstring>
#include <stdexcept>

namespace rpc::gpu {
namespace {
template <class T> void vertex(Uint32 slot, const T& value) {
    SDL_PushGPUVertexUniformData(commands(), slot, &value, sizeof(value));
}

template <class T> void fragment(Uint32 slot, const T& value) {
    SDL_PushGPUFragmentUniformData(commands(), slot, &value, sizeof(value));
}

struct alignas(16) SurfaceId {
    int value;
};
struct Paint {
    Vector4 tint;
    Vector3 glow;
    int surface;
    Vector4 body;
};
struct Part {
    Vector3 fabricMotion;
    int surface;
    Vector4 detail;
    float16 model, former;
};
static_assert(sizeof(Part) == 160 && offsetof(Part, surface) == 12 && offsetof(Part, detail) == 16);
static_assert(sizeof(Palette) == 3600);

struct Costume {
    Vector4 tint, detail;
    int surface;
    float soak;
    Sint32 cameraOwner;
    float lodFade;
    alignas(16) SkinZones zones;
    Vector4 blend;
    alignas(16) Vector2 folds;
    float backing;
};
static_assert(sizeof(Paint) == 48 && sizeof(Costume) == 208 && offsetof(Costume, soak) == 36 &&
              offsetof(Costume, cameraOwner) == 40 && offsetof(Costume, lodFade) == 44 &&
               offsetof(Costume, zones) == 48 && offsetof(Costume, folds) == 192 &&
              offsetof(Costume, backing) == 200);

// The spare fourth row of a model carries a threshold between two levels of detail, then water, dirt and speed. Rain and
// dirt lie on every material of a vehicle.
Program program(Layer layer, const Matrix& model) {
    if (model.m3 != 0 && layer != Layer::panes) return Program::transition;
    const bool driven = model.m7 != 0 || model.m11 != 0;
    switch (layer) {
    case Layer::solid: return driven ? Program::lacquer : Program::world;
    case Layer::lacquer: return Program::lacquer;
    case Layer::ground: return Program::ground;
    case Layer::foliage: return Program::canopy;
    case Layer::cards: return Program::card;
    case Layer::windows: return Program::windows;
    case Layer::water: return Program::water;
    case Layer::sky: return Program::sky;
    case Layer::panes: return Program::pane;
    case Layer::weather: return Program::weather;
    }
    throw std::logic_error("Unknown layer");
}

// The kinds that cover most of a figure have a program of their own, the depth pass needs just one.
Program figure(int kind, bool depth) {
    if (kind == 0) return depth ? Program::rigidDepth : Program::rigid;
    if (depth) return Program::personDepth;
    switch (kind) {
    case 1: return Program::skin;
    case 2: return Program::hair;
    case 4: return Program::garment;
    case 8: return Program::strands;
    case 15: return Program::fabric;
    default: return Program::person;
    }
}

// Figures blend with their cover, so all of them share one estimate of the light from their surroundings.
constexpr SDL_FColor softLight{0.65f, 0.65f, 0.65f, 0.65f};
} // namespace

// The tree atlas uses its own render targets, independent of the player's graphics settings.
void Recorder::warmPortraits(const Target& color) {
    pipelines.get(Program::world, color);
    pipelines.get(Program::canopy, color);
}

// Everything a figure wears or carries.
void Recorder::warmFigures(const Target& color) {
    pipelines.get(Program::rigid, color);
    pipelines.get(Program::fabric, color, SDL_GPU_CULLMODE_FRONT);
    pipelines.get(Program::fabric, color, SDL_GPU_CULLMODE_BACK);
    for (bool flag : {false, true})
        for (const auto shader : {Program::person, Program::skin, Program::hair, Program::strands,
                                  Program::garment, Program::fabric})
            pipelines.get(shader, color, true, flag);
}

// The studio shows a person in the editor or a car in the workshop.
void Recorder::warmStudio(const Target& color) {
    for (const auto shader : {Program::world, Program::lacquer, Program::windows})
        pipelines.get(shader, color);
    pipelines.get(Program::pane, color, false, true);
    warmFigures(color);
}

// Pipeline creation can compile driver code. Keep it out of the first frame in a new neighbourhood.
void Recorder::warmScene(const Target& color) {
    pipelines.get(Program::background, color, true, true);
    pipelines.get(Program::weather, color, true, true);
    pipelines.get(Program::object, color, false, true);
    pipelines.get(Program::transition, color, false, true);
    for (const auto shader : {Program::world, Program::lacquer, Program::ground, Program::canopy, Program::card,
                              Program::windows, Program::water, Program::sky})
        pipelines.get(shader, color);
    pipelines.get(Program::grass, color, true);
    pipelines.get(Program::runoff, color, true, true);
    pipelines.get(Program::glow, color);
    for (bool flag : {false, true}) {
        pipelines.get(Program::pane, color, flag, true);
        pipelines.get(Program::object, color, flag);
        pipelines.get(Program::transition, color, flag);
    }
    warmFigures(color);
}

void Recorder::warmDepth(SDL_GPUTextureFormat sun, SDL_GPUTextureFormat cover) {
    for (bool flag : {false, true}) {
        pipelines.get(Program::cover, {SDL_GPU_TEXTUREFORMAT_R16G16_FLOAT, cover}, flag);
        pipelines.get(Program::depth, {SDL_GPU_TEXTUREFORMAT_INVALID, LampShadows::format()}, flag);
        const Target depth{SDL_GPU_TEXTUREFORMAT_INVALID, sun, SDL_GPU_SAMPLECOUNT_1, flag};
        pipelines.get(Program::depth, depth);
        pipelines.get(Program::depth, depth, true);
        pipelines.get(Program::personDepth, depth, true);
        pipelines.get(Program::solidSkinDepth, depth, true);
        pipelines.get(Program::rigidDepth, depth);
    }
}

void Recorder::begin(SDL_GPURenderPass* next, Target format, Program mode, const Frame& frame) {
    if (!next) throw std::logic_error("Missing scene render pass");
    pass = next;
    active = nullptr;
    world.surface = -1;
    target = format;
    this->mode = mode;
    this->frame = frame;
    SDL_SetGPUBlendConstants(pass, softLight);
    vertex(0, frame);
    fragment(0, frame);
    if (tracks())
        trails.advance(frame.origin);
    else
        vertex(2, Vector4{});
}

void Recorder::bind(Program shader, SDL_GPUCullMode cull, bool translucent) {
    auto* pipeline = pipelines.get(shader, target, cull, translucent);
    if (active == pipeline) return;
    SDL_BindGPUGraphicsPipeline(pass, pipeline);
    active = pipeline;
    const bool scenery = shader >= Program::world && shader <= Program::pane;
    if (scenery || (shader >= Program::person && shader <= Program::personDepth)) {
        samplers.bind(pass, !scenery, shader == Program::card || shader == Program::transition);
        if (scenery && shader != Program::grass) SDL_BindGPUVertexSamplers(pass, 0, &samplers.ground(), 1);
    }
}

void Recorder::background(Color sky, Color horizon) {
    bind(Program::background, true, true);
    fragment(0, std::array{ColorNormalize(sky), ColorNormalize(horizon), Vector4{frame.linearTarget, 0, 0, 0}});
    SDL_DrawGPUPrimitives(pass, 3, 1, 0, 0);
    fragment(0, frame);
}

void Recorder::paint(const StaticModel::Part& part) {
    if (mode == Program::world) {
        samplers.object(pass, part.maps);
        fragment(1, Paint{ColorNormalize(part.tint), part.glow, world.surface, part.body});
    } else if (mode == Program::cover) {
        fragment(0, SurfaceId{world.surface});
    }
}

// The driver sees the drops on wet panes from behind. Maps for shadows and shelter take the whole mesh at once.
void Recorder::geometry(const MeshBuffer& mesh, Matrix model, Layer layer) {
    const bool rain = layer == Layer::weather;
    const bool wetPane = layer == Layer::panes && frame.raindrops > 0 && model.m7 > 0 && model.m15 >= 1;
    bind(shading() ? program(layer, model) : mode, rain || wetPane, rain || layer == Layer::panes);
    const auto placement = MatrixToFloatV(model);
    const auto last = tracks() ? MatrixToFloatV(trails.follow(mesh, model)) : placement;
    const auto differs = [](const float16& a, const float16& b) { return std::memcmp(&a, &b, sizeof(a)) != 0; };
    const bool changed = world.surface != (rain ? 13 : 0);
    if (changed || differs(world.model, placement) || differs(world.former, last)) {
        world.model = placement;
        world.former = last;
        world.surface = rain ? 13 : 0;
        SDL_PushGPUVertexUniformData(commands(), 1, &world, offsetof(World, placements));
    }
    if (changed) paint({});
    if (shading() && !rain) mesh.draw(pass, layer);
    else mesh.draw(pass);
}

void Recorder::place(std::span<const Placement> placements) {
    if (placements.size_bytes() > sizeof(world.placements)) throw std::out_of_range("Too many instances");
    std::memcpy(world.placements.data(), placements.data(), placements.size_bytes());
    world.surface = 12;
    // The vertex shader indexes the tail only up to the number of submitted instances.
    const auto bytes = offsetof(World, placements) + placements.size_bytes();
    SDL_PushGPUVertexUniformData(commands(), 1, &world, static_cast<Uint32>(bytes));
}

void Recorder::instances(std::span<const StaticModel::Part> parts, std::span<const Placement> placements,
                         bool fading) {
    place(placements);
    const auto shader = !shading() ? mode : fading ? Program::transition : Program::object;
    for (const auto& part : parts) {
        bind(shader, part.doubleSided);
        paint(part);
        part.mesh.draw(pass, static_cast<Uint32>(placements.size()));
    }
}

// world.fs uses its alpha for ambient light. Only RGB takes the opacity of this sheet.
void Recorder::glass(const StaticModel::Part& part, std::span<const Placement> placements) {
    const bool fading =
        std::ranges::any_of(placements, [](const auto& p) { return std::abs(p.rotation.x) >= 2; });
    place(placements);
    bind(fading ? Program::transition : Program::object, false, true);
    paint(part);
    const float alpha = part.tint.a / 255.0f;
    SDL_SetGPUBlendConstants(pass, {alpha, alpha, alpha, alpha});
    part.mesh.draw(pass, static_cast<Uint32>(placements.size()));
    SDL_SetGPUBlendConstants(pass, softLight);
}

void Recorder::pose(Pose& pose, const Matrix& model, Vector4 weights, float wetness, bool owner) {
    cameraOwner = owner;
    blend = weights;
    soak = wetness;
    const Palette palette{weights, pose.palette()};
    vertex(3, palette);
    if (mode != Program::depth && frame.folds > 0) {
        fragment(1, creases(pose));
        world.surface = -1;
    }
    if (!tracks()) return;
    const auto& last = trails.follow(pose, palette, model);
    vertex(2, last.palette);
    former = last.model;
}

void Recorder::part(const MeshBuffer& mesh, Matrix transform, SDL_GPUTexture* texture, int kind, Vector4 tint,
                    Vector4 detail, bool translucent, SDL_GPUTexture* patterns, const Fabric& fabric,
                    const SkinZones& zones, float lodFade, float backing, bool solidShadow) {
    const bool depth = mode == Program::depth;
    const bool openwork = kind == 15 && translucent;
    if (depth && translucent && !openwork) return;
    const auto shader = figure(kind, depth);
    world.surface = -1;
    const auto last = !tracks() ? transform : kind == 0 ? trails.follow(mesh, transform) : former;
    vertex(1, Part{fabric.motion, kind, detail, MatrixToFloatV(transform), MatrixToFloatV(last)});
    if (depth && solidShadow) {
        bind(Program::solidSkinDepth, true);
        mesh.draw(pass);
        return;
    }
    fragment(2, Costume{tint, detail, kind, soak, cameraOwner, lodFade, zones, blend, fabric.folds, backing});
    const auto draw = [&](SDL_GPUCullMode cull) {
        bind(shader, cull, translucent && !openwork);
        samplers.diffuse(pass, texture);
        if (patterns && !depth) samplers.patterns(pass, patterns);
        mesh.draw(pass);
    };
    // Blend the inside of a flared hem before the outside, keeping depth for opaque trims.
    if (openwork && !depth) {
        draw(SDL_GPU_CULLMODE_FRONT);
        draw(SDL_GPU_CULLMODE_BACK);
    } else {
        draw(kind == 0 ? SDL_GPU_CULLMODE_BACK : SDL_GPU_CULLMODE_NONE);
    }
}

void Recorder::grass(const Lawn& lawn, const Skylight& sky) {
    bind(Program::grass, true);
    world.surface = 0;
    paint({});
    struct {
        Vector4 block;
        std::array<Vector4, 9> tiles;
    } const place{{sky.origin().x, sky.origin().y, sky.origin().z, 0}, lawn.tiles()};
    vertex(1, place);
    const SDL_GPUTextureSamplerBinding maps[]{samplers.texels(lawn.texture()), samplers.texels(sky.fromAbove()),
                                              samplers.ground()};
    SDL_BindGPUVertexSamplers(pass, 0, maps, Uint32(std::size(maps)));
    SDL_DrawGPUPrimitives(pass, Lawn::vertices, Lawn::instances, 0, 0);
    world.surface = -1;
}

// Rain that runs off the roofs in the map from above, see shaders/runoff.vs.
void Recorder::runoff(const Skylight& sky) {
    constexpr int across = 160, vertices = 24;
    bind(Program::runoff, true, true);
    world.surface = 13;
    paint({});
    vertex(1, Vector4{sky.origin().x, sky.origin().y, sky.origin().z, float(across)});
    const auto map = samplers.texels(sky.fromAbove());
    SDL_BindGPUVertexSamplers(pass, 0, &map, 1);
    SDL_DrawGPUPrimitives(pass, vertices, across * across, 0, 0);
    world.surface = -1;
}

void Recorder::halos(const Lamps& lamps, const Skyline& skyline) {
    const auto draw = [&](SDL_GPUBuffer* entries, int count) {
        if (!count) return;
        bind(Program::glow);
        SDL_BindGPUVertexStorageBuffers(pass, 0, &entries, 1);
        SDL_DrawGPUPrimitives(pass, 4, Uint32(count), 0, 0);
    };
    draw(lamps.entries(), lamps.count());
    if (frame.skySun.w > 0) draw(skyline.entries(), skyline.count());
}
} // namespace rpc::gpu
