#pragma once

#include "rig.hpp"

#include <array>
#include <cstdint>
#include <memory>
#include <vector>

namespace rpc::hair {
enum class Area { chest, back, arms, forearms, buttocks, legs, intimate };
constexpr int areas = 7;

// The order of the forms belongs to the save format, see games/linden/character/body_hair.lua.
struct Growth {
    Area area{};
    int form = 1;        // one is shaved
    float length = 0.0f; // metres
    float curl = 0.0f;   // from straight to frizzy, 0 to 1
    float lift = 1.0f;   // height above the skin compared to natural hair
    float mess = 0.0f;   // from combed to tousled, 0 to 1
    std::uint32_t color = 0;
};

struct Skin {
    std::shared_ptr<const BodyShape> shape;
    float knit = -1.0f; // height in metres up to which a stocking hides the hair
};

// Tufts in a random order. Any first part of them covers the figure evenly.
struct Tufts {
    std::vector<float> positions, normals, uv, tangents, joints, weights;
    std::vector<Color> colors;
    std::size_t size() const { return positions.size() / 3; }
};

// Let hair grow on all skin that no cloth covers. Each result stays below the limit of 16-bit indices.
// The last mesh stands in for all others at a distance, with fewer but wider tufts. Any thread may call this, the render
// thread finishes the meshes.
std::vector<std::unique_ptr<SkinMesh>> grow(const Pose& pose, const std::vector<Skin>& skins,
                                            const std::vector<std::shared_ptr<const BodyShape>>& cloth,
                                            const std::vector<Growth>& growth);
} // namespace rpc::hair
