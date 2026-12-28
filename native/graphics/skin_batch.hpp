#pragma once

#include "rig.hpp"

#include <sol/sol.hpp>

#include <cstdint>
#include <stdexcept>
#include <utility>
#include <vector>

namespace rpc {
// Keep the selected meshes and surfaces alive between outfit changes, including in the shadow passes.
class SkinBatch {
    struct Part {
        sol::object meshOwner, textureOwner;
        const SkinMesh* mesh;
        const Surface* texture;
        int kind;
        std::uint32_t color, accent;
        float variant;
        bool transparent, nearOnly;
    };

  public:
    void add(sol::object mesh, sol::object texture, int kind, std::uint32_t color, std::uint32_t accent,
             float variant, bool transparent, bool nearOnly) {
        const auto* shape = mesh.as<sol::optional<SkinMesh*>>().value_or(nullptr);
        const auto* surface = texture.as<sol::optional<Surface*>>().value_or(nullptr);
        if (!shape || !surface) throw std::invalid_argument("Missing character mesh or texture");
        parts.push_back({std::move(mesh), std::move(texture), shape, surface, kind, color, accent,
                         variant, transparent, nearOnly});
    }

    template <class Renderer> void draw(Renderer& renderer, bool detailed) const {
        for (const auto& part : parts) {
            if (part.nearOnly && !detailed) continue;
            renderer.part(*part.mesh, *part.texture, part.kind, part.color, part.accent,
                          part.variant, part.transparent);
        }
    }

  private:
    std::vector<Part> parts;
};
} // namespace rpc
