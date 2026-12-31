#pragma once

#include "gpu/pipelines.hpp"

#include <vector>

namespace rpc::gpu {
// The styles to build before the player can see them. A program that is missing here stops the first frame that
// needs it.
using PipelineStyles = std::vector<PipelineStyle>;

// The tree atlas uses its own render targets, independent of the player's graphics settings.
PipelineStyles portraitStyles(const Target& color);
// The studio shows a person in the editor or a car in the workshop.
PipelineStyles studioStyles(const Target& color);
PipelineStyles sceneStyles(const Target& color);
// Shadows of the sun and the lamps, and the cover from the sky.
PipelineStyles depthStyles(SDL_GPUTextureFormat sun, SDL_GPUTextureFormat cover);
} // namespace rpc::gpu
