#pragma once

#include "color.hpp"
#include "fabric.hpp"
#include "rig.hpp"
#include "lod_fade.hpp"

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
        Fabric fabric{};
        SkinZones zones{};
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

    void zone(std::size_t index, std::size_t zone, std::uint32_t dye, float cloth) {
        parts.at(index - 1).zones.at(zone - 1) = skinDetail(dye, cloth);
    }

    // Keep motion independent of dye, print and the current position of a jacket's fastener.
    void drape(std::size_t index, float side, float trail, float twist) {
        parts.at(index - 1).fabric.motion = {side, trail, twist};
    }

    void fasten(std::size_t index, float amount, float top, float bottom) {
        auto& detail = parts.at(index - 1).detail;
        detail = {amount, top, bottom, detail.w};
    }

    // The cloth of this part gathers at bent joints, in folds of this depth and width in metres.
    void fold(std::size_t index, float depth, float width) { parts.at(index - 1).fabric.folds = {depth, width}; }

    // Keep indices stable when a hand prop temporarily replaces a padded glove.
    void show(std::size_t index, bool visible) { parts.at(index - 1).visible = visible; }

    // Keep the opaque hair core and the whole garment silhouette in distant passes.
    template <class Renderer>
    void draw(Renderer& renderer, bool detailed, sol::optional<float> distance,
              sol::optional<unsigned> actor, sol::optional<bool> reference) const {
        const float metres = distance.value_or(0);
#ifdef RPC_GPU
        if (distance) {
            const LodFade fade(metres, actor.value_or(0), reference.value_or(false));
            for (const auto& part : parts) {
                if (!part.visible || (part.kind == 19 && metres >= 14)) continue;
                drawPart(renderer, part, fade, &part == &parts.front());
            }
            return;
        }
#endif
        const bool distant = metres >= 30;
        for (const auto& part : parts) {
            if (!part.visible || (detailed ? part.farOnly : part.nearOnly)) continue;
            if (part.kind == 19 && metres >= 14) continue;
            if (part.kind == 6 && metres >= 8) continue;
            if (distant && part.kind == 8) continue;
            const bool solid = distant && part.kind == 15 && part.transparent;
            const auto dye = solid ? part.color | 0xff000000u : part.color;
            renderer.part(*part.mesh, *part.texture, part.kind, dye, part.detail, part.transparent && !solid,
                          part.fabric, part.zones, distant);
        }
    }

  private:
#ifdef RPC_GPU
    // Alpha fades are for transparent layers only. Solid pairs use complementary pixel masks.
    template <class Renderer>
    static void drawPart(Renderer& renderer, const Part& part, const LodFade& fade, bool mainSkin) {
        const bool openwork = part.kind == 15 && part.transparent;
        auto draw = [&](bool far, float amount) {
            const bool solid = openwork && fade.backing == 1;
            // Main skin uses an opaque JPEG. fabricColor returns solid white in the depth pass.
            const bool solidShadow = fade.compactShadow && ((mainSkin && part.kind == 1) || part.kind == 15);
            renderer.part(*part.mesh, *part.texture, part.kind, solid ? part.color | 0xff000000u : part.color,
                          part.detail, part.transparent && !solid, part.fabric, part.zones, far, amount,
                          openwork ? fade.backing : 0, solidShadow);
        };
        // Use one silhouette per caster. Keep texture cutouts on the normal depth path.
        if (fade.compactShadow && renderer.shadowPass()) {
            if (part.kind == 3 || part.kind == 5 || part.kind == 6 || part.kind == 7 ||
                part.kind == 8 || part.kind == 19) return;
            draw(true, 0);
            return;
        }
        if (part.kind == 7) {
            if (fade.teeth < 1) draw(false, fade.teeth);
            return;
        }
        if (part.kind == 6 || part.kind == 8 || part.kind == 19) {
            const float amount = part.kind == 6 ? fade.lashes : part.kind == 8 ? fade.tips :
                                 part.farOnly ? 1 - fade.tufts : part.nearOnly ? fade.tufts : 0;
            if (amount < 1) draw(false, amount);
            return;
        }
        const float amount = mainSkin ? fade.head : part.kind == 1 ? fade.skin :
                             part.kind == 2 ? fade.hair : fade.clothes;
        if (amount == 0 || (amount < 1 && !part.mesh->distantTriangles())) {
            draw(false, 0);
        } else if (amount == 1) {
            draw(true, 0);
        } else {
            draw(false, amount);
            draw(true, -amount);
        }
    }
#endif
    std::vector<Part> parts;
};
} // namespace rpc
