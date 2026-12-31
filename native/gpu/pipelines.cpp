#include "pipelines.hpp"
#include "mesh.hpp"
#include "parallel.hpp"
#include "shader.hpp"

#include <stdexcept>
#include <string>
#include <vector>

namespace rpc::gpu {
namespace {
struct Stages {
    const char *vertex, *fragment;
    SDL_GPUVertexInputState input;
};

// Surface zero skips skinning. Supply the unused inputs from the start of the same world vertex.
SDL_GPUVertexInputState rigidInput() {
    const auto world = MeshBuffer::input(false);
    const auto person = MeshBuffer::input(true);
    static const auto attributes = [world, person] {
        std::vector data(person.vertex_attributes, person.vertex_attributes + person.num_vertex_attributes);
        for (auto i = world.num_vertex_attributes; i < person.num_vertex_attributes; ++i) {
            data[i].buffer_slot = 0;
            data[i].offset = 0;
        }
        return data;
    }();
    return {world.vertex_buffer_descriptions, world.num_vertex_buffers, attributes.data(),
            person.num_vertex_attributes};
}

Stages stages(Program program) {
    switch (program) {
    case Program::background:
        return {"screen.vs", "background.fs", {}};
    case Program::world:
        return {"world.vs", "world.fs", MeshBuffer::input(false)};
    case Program::transition:
        return {"world.vs", "transition.fs", MeshBuffer::input(false)};
    case Program::canopy:
        return {"world.vs", "canopy.fs", MeshBuffer::input(false)};
    case Program::lacquer:
        return {"world.vs", "lacquer.fs", MeshBuffer::input(false)};
    case Program::ground:
        return {"world.vs", "ground.fs", MeshBuffer::input(false)};
    case Program::windows:
        return {"world.vs", "casement.fs", MeshBuffer::input(false)};
    case Program::water:
        return {"world.vs", "water.fs", MeshBuffer::input(false)};
    case Program::sky:
        return {"world.vs", "sky.fs", MeshBuffer::input(false)};
    case Program::object:
        return {"world.vs", "object.fs", MeshBuffer::input(false)};
    case Program::weather:
        return {"world.vs", "weather.fs", MeshBuffer::input(false)};
    case Program::card:
        return {"world.vs", "card.fs", MeshBuffer::input(false)};
    case Program::grass:
        return {"grass.vs", "grass.fs", {}};
    case Program::runoff:
        return {"runoff.vs", "weather.fs", {}};
    case Program::pane:
        return {"world.vs", "pane.fs", MeshBuffer::input(false)};
    case Program::depth:
        return {"caster.vs", "depth.fs", MeshBuffer::input(false)};
    case Program::cover:
        return {"caster.vs", "cover.fs", MeshBuffer::input(false)};
    case Program::solidSkinDepth:
        return {"person.vs", "depth.fs", MeshBuffer::input(true)};
    case Program::person:
    case Program::personDepth:
        return {"person.vs", "person.fs", MeshBuffer::input(true)};
    case Program::skin:
        return {"person.vs", "skin.fs", MeshBuffer::input(true)};
    case Program::hair:
        return {"person.vs", "hair.fs", MeshBuffer::input(true)};
    case Program::strands:
        return {"person.vs", "strands.fs", MeshBuffer::input(true)};
    case Program::garment:
        return {"person.vs", "garment.fs", MeshBuffer::input(true)};
    case Program::fabric:
        return {"person.vs", "fabric.fs", MeshBuffer::input(true)};
    case Program::rigid:
    case Program::rigidDepth:
        return {"person.vs", "person.fs", rigidInput()};
    case Program::glow:
        return {"glow.vs", "glow.fs", {}};
    }
    throw std::runtime_error("Unknown GPU program");
}

// Hair, glasses and lashes can blend even on parts that write depth.
SDL_GPUColorTargetBlendState blendState(Program program, SDL_GPUTextureFormat target) {
    const bool glow = program == Program::glow;
    const bool alpha = isFigure(program) || program == Program::pane || program == Program::runoff ||
                       program == Program::weather;
    if (!glow && !alpha) return {};

    SDL_GPUColorTargetBlendState blend{};
    blend.enable_blend = true;
    blend.src_color_blendfactor = glow ? SDL_GPU_BLENDFACTOR_ONE : SDL_GPU_BLENDFACTOR_SRC_ALPHA;
    blend.dst_color_blendfactor =
        glow ? SDL_GPU_BLENDFACTOR_ONE_MINUS_SRC_COLOR : SDL_GPU_BLENDFACTOR_ONE_MINUS_SRC_ALPHA;
    // Halos never clip display values to white. Light simply adds up.
    if (glow && target == lightFormat) blend.dst_color_blendfactor = SDL_GPU_BLENDFACTOR_ONE;
    blend.src_alpha_blendfactor = blend.src_color_blendfactor;
    blend.dst_alpha_blendfactor = SDL_GPU_BLENDFACTOR_ONE_MINUS_SRC_ALPHA;
    // The alpha of collected light holds the share that came from the surroundings. Halos, panes, rain and spray keep it,
    // a figure takes the constant that Recorder::begin sets.
    if (target == lightFormat) {
        const bool figure = isFigure(program);
        blend.src_alpha_blendfactor = figure ? SDL_GPU_BLENDFACTOR_CONSTANT_COLOR : SDL_GPU_BLENDFACTOR_ZERO;
        blend.dst_alpha_blendfactor = figure ? SDL_GPU_BLENDFACTOR_ONE_MINUS_SRC_ALPHA : SDL_GPU_BLENDFACTOR_ONE;
    }
    blend.color_blend_op = blend.alpha_blend_op = SDL_GPU_BLENDOP_ADD;
    return blend;
}

// The background and the halos are no surfaces and have no output for motion and colour. A clear pane leaves both
// to what stands behind it.
SDL_GPUColorTargetBlendState surfaceState(Program program) {
    SDL_GPUColorTargetBlendState state{};
    state.enable_color_write_mask = program == Program::background || program == Program::glow ||
                                    program == Program::pane;
    return state;
}

// Strands of hair, glasses and drops leave their share of what is behind them. Their cover adds up to a whole
// in front of a solid surface, or chipped.fs would take soft lashes and strands for brittle stone.
SDL_GPUColorTargetBlendState albedoState(Program program, bool translucent) {
    auto state = surfaceState(program);
    state.enable_blend = isFigure(program) || translucent;
    state.src_color_blendfactor = SDL_GPU_BLENDFACTOR_SRC_ALPHA;
    state.src_alpha_blendfactor = SDL_GPU_BLENDFACTOR_ONE;
    state.dst_color_blendfactor = state.dst_alpha_blendfactor = SDL_GPU_BLENDFACTOR_ONE_MINUS_SRC_ALPHA;
    state.color_blend_op = state.alpha_blend_op = SDL_GPU_BLENDOP_ADD;
    return state;
}

// Entries of a map keep their place, so every worker can fill its own while the map stays as it is.
template <class Map, class Build> void fillMissing(Map& entries, const Build& build) {
    std::vector<typename Map::value_type*> missing;
    for (auto& entry : entries)
        if (!entry.second) missing.push_back(&entry);
    inParallel(missing.size(), [&](size_t i) { missing[i]->second.reset(build(missing[i]->first)); });
}
} // namespace

SDL_GPUGraphicsPipeline* Pipelines::get(const PipelineStyle& style) {
    const auto& pipeline = pipelines[style];
    if (!pipeline) warm({&style, 1});
    return pipeline.get();
}

void Pipelines::warm(std::span<const PipelineStyle> styles) {
    for (const auto& style : styles) {
        const auto [vertex, fragment, input] = stages(style.program);
        shaders.try_emplace(vertex);
        shaders.try_emplace(fragment);
        pipelines.try_emplace(style);
    }
    fillMissing(shaders, [](std::string_view name) { return loadShader(name.data()); });
    fillMissing(pipelines, [this](const PipelineStyle& style) { return build(style); });
}

SDL_GPUGraphicsPipeline* Pipelines::build(const PipelineStyle& style) const {
    const auto& [program, target, cull, translucent] = style;
    const bool color = target.color != SDL_GPU_TEXTUREFORMAT_INVALID;
    const bool depth = target.depth != SDL_GPU_TEXTUREFORMAT_INVALID;
    if (!color && !depth) throw std::runtime_error("GPU pipeline requires a render target");

    const auto [vertex, fragment, input] = stages(program);
    const bool glow = program == Program::glow;
    SDL_GPUGraphicsPipelineCreateInfo info{};
    info.vertex_shader = shaders.at(vertex).get();
    info.fragment_shader = shaders.at(fragment).get();
    info.vertex_input_state = input;
    info.primitive_type = glow || program == Program::grass ? SDL_GPU_PRIMITIVETYPE_TRIANGLESTRIP : SDL_GPU_PRIMITIVETYPE_TRIANGLELIST;
    info.rasterizer_state.front_face = SDL_GPU_FRONTFACE_COUNTER_CLOCKWISE;
    info.rasterizer_state.cull_mode = glow ? SDL_GPU_CULLMODE_NONE : cull;
    info.rasterizer_state.enable_depth_clip = !target.clamp;
    info.multisample_state.sample_count = target.samples;
    info.depth_stencil_state.enable_depth_test = depth;
    info.depth_stencil_state.enable_depth_write = depth && !translucent && !glow;
    const bool camera = color && program != Program::cover;
    info.depth_stencil_state.compare_op =
        camera ? SDL_GPU_COMPAREOP_GREATER_OR_EQUAL : SDL_GPU_COMPAREOP_LESS_OR_EQUAL;
    info.target_info.has_depth_stencil_target = depth;
    info.target_info.depth_stencil_format = target.depth;
    SDL_GPUColorTargetDescription outputs[]{{target.color, blendState(program, target.color)},
                                            {target.motionFormat(), surfaceState(program)},
                                            {albedoFormat, albedoState(program, translucent)}};
    if (translucent && (program == Program::object || program == Program::transition)) {
        // The object shader writes ambient light in alpha. Preserve it and both surfaces behind the glass.
        auto& blend = outputs[0].blend_state;
        blend.enable_blend = true;
        blend.src_color_blendfactor = SDL_GPU_BLENDFACTOR_CONSTANT_COLOR;
        blend.dst_color_blendfactor = SDL_GPU_BLENDFACTOR_ONE_MINUS_CONSTANT_COLOR;
        blend.src_alpha_blendfactor = SDL_GPU_BLENDFACTOR_ZERO;
        blend.dst_alpha_blendfactor = SDL_GPU_BLENDFACTOR_ONE;
        blend.color_blend_op = blend.alpha_blend_op = SDL_GPU_BLENDOP_ADD;
        outputs[1].blend_state.enable_color_write_mask = true;
        outputs[2].blend_state = outputs[1].blend_state;
    }
    if (color) {
        info.target_info.color_target_descriptions = outputs;
        info.target_info.num_color_targets = target.layers();
    }

    if (auto* pipeline = SDL_CreateGPUGraphicsPipeline(device(), &info)) return pipeline;
    throw std::runtime_error(std::string("GPU pipeline ") + vertex + " + " + fragment + ": " + SDL_GetError());
}
} // namespace rpc::gpu
