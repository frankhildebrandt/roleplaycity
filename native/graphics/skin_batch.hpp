#pragma once

#include "color.hpp"
#include "rig.hpp"

#include <sol/sol.hpp>

#include <cstdint>
#include <stdexcept>
#include <utility>
#include <vector>

namespace rpc {
inline Vector4 skinDetail(std::uint32_t accent, float variant) {
    auto detail = ColorNormalize(color(accent));
    detail.w = variant;
    return detail;
}

// Keep the selected meshes and surfaces alive between outfit changes, including in the shadow passes.
class SkinBatch {
    struct Part {
        sol::object meshOwner, textureOwner;
        const SkinMesh* mesh;
        const Surface* texture;
        int kind;
        std::uint32_t color;
        Vector4 detail;
        bool transparent, nearOnly, farOnly;
        bool visible = true;
        Vector3 motion{};
    };

  public:
    // A mobile cuff returns zero, a flared shirt its half-width at hand height, a fixed mesh nil.
    std::optional<float> add(sol::object mesh, sol::object texture, int kind, std::uint32_t color,
                             std::uint32_t accent, float variant, bool transparent, bool nearOnly,
                             sol::optional<bool> farOnly) {
        const auto* shape = mesh.as<sol::optional<SkinMesh*>>().value_or(nullptr);
        const auto* surface = texture.as<sol::optional<Surface*>>().value_or(nullptr);
        if (!shape || !surface) throw std::invalid_argument("Missing character mesh or texture");
        parts.push_back({std::move(mesh), std::move(texture), shape, surface, kind, color,
                         skinDetail(accent, variant), transparent, nearOnly, farOnly.value_or(false)});
        return shape->drapeWidth();
    }

    // Keep motion independent of dye, print and the current position of a jacket's fastener.
    void drape(std::size_t index, float side, float trail, float twist) {
        parts.at(index - 1).motion = {side, trail, twist};
    }

    void fasten(std::size_t index, float amount, float top, float bottom) {
        auto& detail = parts.at(index - 1).detail;
        detail = {amount, top, bottom, detail.w};
    }

    // Keep indices stable when a hand prop temporarily replaces a padded glove.
    void show(std::size_t index, bool visible) { parts.at(index - 1).visible = visible; }

    template <class Renderer> void draw(Renderer& renderer, bool detailed) const {
        for (const auto& part : parts) {
            if (!part.visible || (detailed ? part.farOnly : part.nearOnly)) continue;
            renderer.part(*part.mesh, *part.texture, part.kind, part.color, part.detail, part.transparent, part.motion);
        }
    }

  private:
    std::vector<Part> parts;
};
} // namespace rpc
