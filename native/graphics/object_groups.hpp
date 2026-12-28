#pragma once

#include "objects.hpp"

#include <algorithm>
#include <stdexcept>
#include <vector>

namespace rpc {
// Immutable placements between two visibility queries. Keep transforms native across all passes.
class ObjectGroups {
    struct Item {
        Placement pose;
        double x, z, radius, range, close, middle;
        int shape, maxLevel, previous;
    };
    struct View {
        double x, z, sx, sz, shadow;
        bool reflected;
    };

  public:
    struct Batch {
        int shape, level;
        std::vector<Placement> placements;
    };

    void clear() {
        items.clear();
        used.clear();
        for (auto& batch : groups) batch.placements.clear();
    }

    void add(int shape, int maxLevel, int previous, double x, double z, double radius, double range,
             double close, double middle, float px, float py, float pz, float yaw, float scale) {
        if (shape <= 0 || shape > int(groups.size() / 3) + 1 || maxLevel < 0 || maxLevel > 2)
            throw std::invalid_argument("Invalid scenery group");
        if (shape > int(groups.size() / 3))
            for (int level = 0; level <= 2; ++level) groups.push_back({shape, level, {}});
        items.push_back({{{px, py, pz}, yaw, scale}, x, z, radius, range, close, middle,
                         shape, maxLevel, previous});
    }

    int previous(size_t index) const { return items.at(index - 1).previous; }
    const Batch& batch(size_t index) const { return groups[used.at(index - 1)]; }
    int shape(size_t index) const { return batch(index).shape; }

    int collect(double x, double z, double sx, double sz, double shadow, bool reflected) {
        for (auto i : used) groups[i].placements.clear();
        used.clear();
        const View view{x, z, sx, sz, shadow, reflected};
        for (auto& item : items) {
            const int level = visible(item, view);
            if (level < 0) continue;
            const size_t key = 3 * (item.shape - 1) + std::min(item.maxLevel, level);
            auto& stream = groups[key].placements;
            if (stream.empty()) used.push_back(key);
            stream.push_back(item.pose);
        }
        return int(used.size());
    }

  private:
    // The main camera owns the LOD hysteresis. Mirrors and shadow maps only consult it.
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
            const double mirror = std::min(60.0, item.radius * 28) + item.radius;
            if (distance > mirror * mirror) return -1;
            return distance < 8 * 8 ? 0 : distance < 36 * 36 ? 1 : 2;
        }
        const double close = item.close * (item.previous == 0 ? 1.12 : 1);
        const double middle = item.middle * (item.previous == 0 || item.previous == 1 ? 1.1 : 1);
        const int level = distance < close * close ? 0 : distance < middle * middle ? 1 : 2;
        if (track) item.previous = level;
        return level;
    }

    std::vector<Item> items;
    std::vector<Batch> groups;
    std::vector<size_t> used;
};
} // namespace rpc
