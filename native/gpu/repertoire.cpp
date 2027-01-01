#include "repertoire.hpp"
#include "graphics/lamp_shadows.hpp"

namespace rpc::gpu {
namespace {
constexpr auto twoSided = SDL_GPU_CULLMODE_NONE;
constexpr auto oneSided = SDL_GPU_CULLMODE_BACK;

// Everything a figure wears or carries.
void addFigures(PipelineStyles& styles, const Target& color) {
    styles.push_back({Program::rigid, color});
    styles.push_back({Program::fabric, color, SDL_GPU_CULLMODE_FRONT});
    styles.push_back({Program::fabric, color, oneSided});
    for (const auto program : {Program::person, Program::skin, Program::hair, Program::strands, Program::garment,
                               Program::fabric})
        for (const bool translucent : {false, true})
            styles.push_back({program, color, twoSided, translucent});
}
} // namespace

PipelineStyles portraitStyles(const Target& color) { return {{Program::world, color}, {Program::canopy, color}}; }

PipelineStyles studioStyles(const Target& color) {
    PipelineStyles styles{{Program::world, color},
                          {Program::lacquer, color},
                          {Program::windows, color},
                          {Program::pane, color, oneSided, true}};
    addFigures(styles, color);
    return styles;
}

PipelineStyles sceneStyles(const Target& color) {
    PipelineStyles styles{{Program::background, color, twoSided, true},
                          {Program::weather, color, twoSided, true},
                          {Program::runoff, color, twoSided, true},
                          {Program::grass, color, twoSided},
                          {Program::object, color, oneSided, true},
                          {Program::transition, color, oneSided, true}};
    for (const auto program : {Program::world, Program::lacquer, Program::ground, Program::canopy, Program::card,
                               Program::windows, Program::water, Program::sky, Program::glow})
        styles.push_back({program, color});
    for (const auto cull : {oneSided, twoSided}) {
        styles.push_back({Program::pane, color, cull, true});
        styles.push_back({Program::object, color, cull});
        styles.push_back({Program::transition, color, cull});
    }
    addFigures(styles, color);
    return styles;
}

PipelineStyles figureDepths(const Target& target) {
    return {{Program::personDepth, target, twoSided}, {Program::solidSkinDepth, target, twoSided}, {Program::rigidDepth, target}};
}

PipelineStyles depthStyles(SDL_GPUTextureFormat sun, SDL_GPUTextureFormat cover) {
    const Target sky{SDL_GPU_TEXTUREFORMAT_R16G16_FLOAT, cover};
    const Target lamp{SDL_GPU_TEXTUREFORMAT_INVALID, LampShadows::format()};
    PipelineStyles styles;
    for (const auto cull : {oneSided, twoSided}) {
        styles.push_back({Program::cover, sky, cull});
        styles.push_back({Program::depth, lamp, cull});
    }
    for (const auto& style : figureDepths(lamp)) styles.push_back(style);
    for (const bool clamp : {false, true}) {
        const Target depth{SDL_GPU_TEXTUREFORMAT_INVALID, sun, SDL_GPU_SAMPLECOUNT_1, clamp};
        for (const auto cull : {oneSided, twoSided})
            styles.push_back({Program::depth, depth, cull});
        for (const auto& style : figureDepths(depth)) styles.push_back(style);
    }
    return styles;
}
} // namespace rpc::gpu
