#pragma once

#include "gpu/lamp.hpp"
#include "graphics/quarters.hpp"

#include <array>
#include <optional>
#include <vector>

namespace rpc::gpu {
// The lamps of distant towns. Each shows as a point with a halo, a dense quarter also as a glow in the air.
class Skyline {
  public:
    static constexpr size_t limit = 12;
    using Glow = std::array<Quarter, limit>;

    void show(bool wanted) { shown = wanted; }
    // Replace all lamps. They reach the graphics memory with the next publish(), which runs once per frame.
    void light(std::vector<DistantLamp> lamps);
    void publish();

    SDL_GPUBuffer* entries() const { return buffer ? buffer->get() : nullptr; }
    int count() const { return shown ? published : 0; }
    // The quarters that glow the most for this eye. Unused places have no lamps.
    Glow glow(Vector3 eye) const;

  private:
    std::vector<DistantLamp> waiting;
    Quarters wanted, quarters;
    std::optional<StorageBuffer> buffer;
    int published = 0;
    bool shown = false, changed = false;
};
} // namespace rpc::gpu
