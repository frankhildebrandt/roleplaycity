#pragma once

#include "gpu/recorder.hpp"
#include "graphics/mover_lamps.hpp"

#include <span>
#include <vector>

namespace rpc::gpu {
// Keeps the figures of a frame, so that every lamp can draw their shadows without asking Lua again.
class Troupe {
  public:
    // One call of Recorder::part().
    struct Costume {
        const MeshBuffer* mesh;
        Matrix transform;
        SDL_GPUTexture* texture;
        int kind;
        Vector4 tint, detail;
        bool translucent;
        Fabric fabric{};
        SkinZones zones{};
        float lodFade = 0, backing = 0;
        bool solidShadow = false;
    };

    void clear();
    // The parts that follow belong to this figure.
    void enter(Pose& pose, const Matrix& model, Vector4 weights);
    void wear(const Costume& costume) { costumes.push_back(costume); }

    // Add the figures closest to the origin to what moves. Only these throw shadows.
    void gather(Movers& movers);
    // Draw those figures in one view from a lamp that stand in its light.
    void draw(Recorder& recorder, const Frustum& view, const Sphere& lit) const;

  private:
    std::span<const Sphere> limbsOf(size_t figure) const;
    bool shown(size_t figure, const Frustum& view) const;

    struct Figure {
        Palette palette;
        size_t costume, limb;
    };
    std::vector<Figure> figures;
    std::vector<Sphere> spheres, limbs;
    std::vector<Costume> costumes;
    std::vector<size_t> cast;
};
} // namespace rpc::gpu
