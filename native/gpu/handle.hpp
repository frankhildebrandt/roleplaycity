#pragma once

#include "gpu/display.hpp"

#include <memory>

namespace rpc::gpu {
// Renderer-owned resources are released together before the window destroys its device.
template <auto release> struct Release {
    void operator()(auto* value) const { release(device(), value); }
};

template <class T, auto release> using Handle = std::unique_ptr<T, Release<release>>;
// A script may terminate between begin and finish. Always close the pass before cancelling its buffer.
struct EndPass {
    void operator()(SDL_GPURenderPass* pass) const noexcept { SDL_EndGPURenderPass(pass); }
};
using PassHandle = std::unique_ptr<SDL_GPURenderPass, EndPass>;

using TextureHandle = Handle<SDL_GPUTexture, SDL_ReleaseGPUTexture>;
using SamplerHandle = Handle<SDL_GPUSampler, SDL_ReleaseGPUSampler>;
using PipelineHandle = Handle<SDL_GPUGraphicsPipeline, SDL_ReleaseGPUGraphicsPipeline>;
using ShaderHandle = Handle<SDL_GPUShader, SDL_ReleaseGPUShader>;
} // namespace rpc::gpu
