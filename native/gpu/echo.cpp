#include "echo.hpp"
#include "pipelines.hpp"
#include "swapchain.hpp"

#include <algorithm>

namespace rpc::gpu {
void Echo::setup() {
    resize(0, 0);
    shrink = ScreenPass("echo.fs", lightFormat);
    nearest = clampSampler(SDL_GPU_FILTER_NEAREST);
    linear = clampSampler(SDL_GPU_FILTER_LINEAR);
}

void Echo::resize(Uint32 width, Uint32 height) {
    forget();
    picture.reset();
    if (width) picture = screenTexture(std::max(1u, width / 2), std::max(1u, height / 2), lightFormat, levels);
}

// The smaller copies hold the light that rough surfaces scatter.
void Echo::record(const PostCamera& camera, SDL_GPUTexture* scene, const Surfaces& seen) {
    if (!picture || !seen.depth) return;
    const SDL_GPUTextureSamplerBinding inputs[]{{scene, linear.get()}, {seen.depth, nearest.get()}};
    const Vector4 depth{camera.projection.m14, camera.projection.m10, 0, 0};
    const std::span<const std::byte> uniforms[]{uniform(depth)};
    fresh = shrink.draw(picture.get(), inputs, uniforms);
    if (fresh) SDL_GenerateMipmapsForGPUTexture(commands(), picture.get());
}
} // namespace rpc::gpu
