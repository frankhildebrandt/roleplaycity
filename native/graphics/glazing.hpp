#pragma once

#include "objects.hpp"

#include <algorithm>
#include <functional>
#include <span>
#include <utility>
#include <vector>

namespace rpc {
using SceneryMesh = decltype(StaticModel::Part::mesh);
// world.vs reads two vectors per instance from an array of 128.
inline constexpr size_t placementBatch = 64;

// Keep one back-to-front order across scenery submissions. Imported glass borrows the mesh but owns
// the placement, including the LOD mask, until the camera has drawn all opaque surfaces and figures.
class Glazing {
    struct Glass {
        const StaticModel::Part* part;
        Placement placement;
    };
    struct Pane {
        float distance;
        const SceneryMesh* mesh;
        union {
            Matrix model;
            Glass glass;
        };
    };
    std::vector<Pane> panes;

  public:
    // StaticModel puts glass last at upload. Shadow and sky maps only take the solid prefix.
    static auto split(std::span<const StaticModel::Part> parts, bool textured) {
        size_t count = parts.size();
        while (count && parts[count - 1].tint.a != 255) --count;
        return std::pair{parts.first(count), parts.subspan(textured ? count : parts.size())};
    }

    bool empty() const { return panes.empty(); }
    void clear() { panes.clear(); }
    void add(float distance, const SceneryMesh& mesh, Matrix model) {
        panes.push_back({distance, &mesh, {.model = model}});
    }
    void add(float distance, const StaticModel::Part& part, Placement placement) {
        panes.push_back({distance, nullptr, {.glass = {&part, placement}}});
    }

    // Only consecutive copies of the same primitive can share a draw without reordering the glass.
    template <class Window, class Object>
    void draw(std::vector<Placement>& scratch, Window window, Object object) {
        std::ranges::sort(panes, std::greater{}, &Pane::distance);
        auto it = panes.begin();
        while (it != panes.end()) {
            if (it->mesh) {
                window(*it->mesh, it->model);
                ++it;
                continue;
            }
            const auto* part = it->glass.part;
            scratch.clear();
            do {
                scratch.push_back(it->glass.placement);
                ++it;
            } while (it != panes.end() && !it->mesh && it->glass.part == part &&
                     scratch.size() < placementBatch);
            object(*part, std::span<const Placement>(scratch));
        }
        scratch.clear();
        clear();
    }
};
} // namespace rpc
