#pragma once

#include "gpu/handle.hpp"

#include <span>

namespace rpc::gpu {
// What a pass does with the picture below it: replace it, brighten it, or cover a share of it given by alpha. A veil
// brings light that is weakened already, a mix does not. Both leave the alpha of the picture alone.
enum class Blend { replace, add, veil, mix };

// One fragment shader over a whole texture. The passes of the film differ only in what they read and write.
class ScreenPass {
  public:
    ScreenPass() = default;
    // A pass that replaces the picture leaves discarded pixels black.
    ScreenPass(const char* fragment, SDL_GPUTextureFormat output, Blend blend = Blend::replace);
    explicit operator bool() const { return pipeline != nullptr; }

    // The uniforms fill the fragment slots in order. Return false when the driver refuses the pass.
    bool draw(SDL_GPUTexture* output, std::span<const SDL_GPUTextureSamplerBinding> inputs,
              std::span<const std::span<const std::byte>> uniforms,
              std::span<SDL_GPUBuffer* const> buffers = {}) const;

  private:
    PipelineHandle pipeline;
    Blend blend{};
};

SamplerHandle clampSampler(SDL_GPUFilter filter);
// A single-sample texture that one pass writes and the next one reads. Smaller levels need their own update.
TextureHandle screenTexture(Uint32 width, Uint32 height, SDL_GPUTextureFormat format, Uint32 levels = 1);

template <class T> std::span<const std::byte> uniform(const T& value) {
    static_assert(sizeof(T) % 16 == 0);
    return std::as_bytes(std::span(&value, 1));
}
} // namespace rpc::gpu
