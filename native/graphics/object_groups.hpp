#pragma once

#include "lod_transition.hpp"
#include "objects.hpp"

#include <sol/sol.hpp>

#include <algorithm>
#include <array>
#include <cstddef>
#include <stdexcept>
#include <string>
#include <tuple>
#include <utility>
#include <vector>

namespace rpc {
// Keep immutable transforms for the life of a map. Only the nearby subset enters a draw pass.
class ObjectGroups {
    struct Item {
        Placement pose;
        double x, z, radius, range, close, middle;
        int shape, maxLevel, previous;
        int outgoing = -1;
        double start = 0;
    };
    struct Asset {
        sol::object owner;
        StaticModel* model{};
    };
    struct View {
        double x, z, sx, sz, shadow;
        bool reflected;
    };

  public:
    struct Batch {
        int shape, level;
        std::vector<Placement> placements;
        std::vector<float> masks{};

        void clear() {
            placements.clear();
            masks.clear();
        }
    };

    // An asset may have been retired outside the new view. Rebind only on its next draw.
    void select(sol::stack_table slots) {
        for (auto& asset : models) asset = {};
        active.clear();
        used.clear();
        cursor = 0;
        for (auto& batch : groups) batch.clear();
        const auto count = slots.size();
        active.reserve(count);
        for (std::size_t i = 1; i <= count; ++i) {
            const auto slot = slots.raw_get<std::size_t>(i);
            if (!slot || slot > items.size()) throw std::invalid_argument("Invalid scenery slot");
            active.push_back(slot - 1);
        }
    }

    std::string history() const {
        std::string result;
        result.reserve(active.size());
        for (auto i : active) result.push_back(static_cast<char>(items[i].previous + 1));
        return result;
    }

    std::size_t add(int shape, int maxLevel, int previous, double x, double z, double radius, double range,
                    double close, double middle, float px, float py, float pz, float yaw, float scale) {
        if (shape <= 0 || shape > int(models.size()) + 1 || maxLevel < 0 || maxLevel > 2)
            throw std::invalid_argument("Invalid scenery group");
        if (shape > int(models.size())) models.emplace_back();
        if (shape > int(groups.size() / 3))
            for (int level = 0; level <= 2; ++level) groups.push_back({shape, level, {}});
        items.push_back({{{px, py, pz}, yaw, scale}, x, z, radius, range, close, middle,
                         shape, maxLevel, previous});
        return items.size();
    }

    int previous(std::size_t index) const { return items[active.at(index - 1)].previous; }
    int shape(std::size_t index) const { return groups[used.at(index - 1)].shape; }

    // What the last pass collected: batches, objects at each level and objects that are changing their level.
    // The finer mesh of a change carries the negative mask, so the object still counts as the coarser one.
    std::tuple<int, int, int, int, int> tally() const {
        std::array<int, 3> levels{};
        int changing = 0;
        for (auto i : used) {
            const auto& batch = groups[i];
            const auto finer = static_cast<int>(
                std::ranges::count_if(batch.masks, [](float mask) { return mask < 0; }));
            levels[batch.level] += static_cast<int>(batch.placements.size()) - finer;
            changing += finer;
        }
        return {static_cast<int>(used.size()), levels[0], levels[1], levels[2], changing};
    }

    void bind(int id, sol::object model) {
        auto* asset = model.as<sol::optional<StaticModel*>>().value_or(nullptr);
        if (!asset) throw std::invalid_argument("Missing scenery model");
        models.at(id - 1) = {std::move(model), asset};
    }

    // Stop only for the first use of a model. Lua can load it without re-entering the draw loop.
    template <class Renderer>
    int draw(Renderer& renderer) {
        for (; cursor < used.size(); ++cursor) {
            const auto& batch = groups[used[cursor]];
            auto* asset = models[batch.shape - 1].model;
            if (!asset) return batch.shape;
            renderer.group(*asset, batch);
        }
        return 0;
    }

    int collect(double x, double z, double sx, double sz, double shadow, bool reflected,
                sol::optional<double> time, sol::optional<double> transition) {
        cursor = 0;
        for (auto i : used) groups[i].clear();
        used.clear();
        const View view{x, z, sx, sz, shadow, reflected};
        const double now = time.value_or(0);
        const double duration = transition.value_or(0);
        const bool primary = shadow < 0 && !reflected;
        for (auto slot : active) {
            auto& item = items[slot];
            const int previous = std::min(item.previous, item.maxLevel);
            const int level = std::min(visible(item, view), item.maxLevel);
            if (level < 0) continue;
            if (primary && previous != level) {
                const auto remaining = item.outgoing == level ? std::max(0.0, duration - (now - item.start)) : 0;
                item.start = now - remaining;
                item.outgoing = previous;
            }
            if (primary && item.outgoing >= 0 && duration > now - item.start && duration > 0) {
                const float mask = lodMask(now - item.start, duration, level < item.outgoing);
                append(item, item.outgoing, -mask);
                append(item, level, mask);
            } else {
                if (primary) item.outgoing = -1;
                append(item, level, 0);
            }
        }
        return int(used.size());
    }

  private:
    // Preserve instancing while a few objects in the group are changing levels.
    void append(const Item& item, int level, float mask) {
        const std::size_t key = 3 * (item.shape - 1) + level;
        auto& batch = groups[key];
        if (batch.placements.empty()) used.push_back(key);
        if (mask != 0) {
            batch.masks.resize(batch.placements.size());
            batch.masks.push_back(mask);
        }
        batch.placements.push_back(item.pose);
    }

    // The main camera owns the LOD hysteresis. Mirrors and shadow maps only consult it.
    // An image shows everything in the same room and distant objects by their size.
    static int visible(Item& item, const View& view) {
        const double dx = item.x - view.x, dz = item.z - view.z;
        const double distance = dx * dx + dz * dz;
        const bool shadows = view.shadow >= 0;
        const bool track = !shadows && !view.reflected;
        double limit = item.range + (item.previous >= 0 ? 4 : 0);
        if (shadows) limit = std::min(limit, view.shadow);
        limit += item.radius;
        if (distance > limit * limit) {
            if (track) item.previous = -1;
            return -1;
        }
        if (!shadows && dx * view.sx + dz * view.sz < -item.radius) return -1;
        if (view.reflected) {
            const double mirror = std::clamp(item.radius * 28, 8.0, 60.0) + item.radius;
            if (distance > mirror * mirror) return -1;
            return distance < 8 * 8 ? 0 : distance < 36 * 36 ? 1 : 2;
        }
        const double close = item.close * (item.previous == 0 ? 1.12 : 1);
        const double middle = item.middle * (item.previous == 0 || item.previous == 1 ? 1.1 : 1);
        const int level = distance < close * close ? 0 : distance < middle * middle ? 1 : 2;
        if (track) item.previous = level;
        return level;
    }

    std::size_t cursor{};
    std::vector<Asset> models;
    std::vector<Item> items;
    std::vector<Batch> groups;
    std::vector<std::size_t> active, used;
};
} // namespace rpc
