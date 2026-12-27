#pragma once

#include <SDL3/SDL_gpu.h>

namespace rpc::gpu {
// Load a signed world asset by GLSL filename. The caller releases it with SDL_ReleaseGPUShader.
// Throws std::runtime_error if the asset cannot be used with the current device.
SDL_GPUShader* loadShader(const char* name);
} // namespace rpc::gpu
