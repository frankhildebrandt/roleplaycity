#include "outfit_lod.hpp"
#include "worker.hpp"
#include <algorithm>
#include <cmath>

namespace {
using Queue = rpc::Worker<std::vector<unsigned short>>;

// Full geometry remains valid at all distances, so a full queue only skips the simplification.
Queue& shared() {
    static Queue queue(32 * 1024 * 1024);
    return queue;
}
} // namespace

rpc::BodyLod rpc::outfitLod(std::vector<float> positions, std::vector<float> normals,
                            std::vector<unsigned short> indices, std::vector<float> secondary,
                            std::vector<float> drape, std::vector<float> joints, std::vector<float> weights) {
    auto bytes = indices.capacity() * sizeof(unsigned short) +
                 sizeof(float) * (positions.capacity() + normals.capacity() + secondary.capacity() +
                                  drape.capacity() + joints.capacity() + weights.capacity());
    struct Input {
        std::vector<float> xyz, n;
        std::vector<unsigned short> triangles;
        std::vector<float> zones, motion, bones, skin;
        std::vector<unsigned short> simplify() const {
            std::vector<unsigned> groups(xyz.size() / 3);
            for (size_t i = 0; i < groups.size(); ++i) {
                auto start = skin.begin() + 4 * i;
                auto bone = bones[std::max_element(start, start + 4) - skin.begin()];
                auto role = zones.empty() ? 0 : std::lround(zones[2 * i]);
                bool pinned = !motion.empty() && motion[3 * i + 1] == 0;
                groups[i] = (static_cast<unsigned>(role) << 10) | (static_cast<unsigned>(bone) << 1) | pinned;
            }
            auto result = bodyLod(xyz, n, triangles, groups);
            if (result.size() * 100 > triangles.size() * 95) return std::vector<unsigned short>{};
            return result;
        }
    };
    Input input{std::move(positions), std::move(normals), std::move(indices), std::move(secondary),
                std::move(drape),     std::move(joints),  std::move(weights)};
    return shared().submit(Queue::Task([data = std::move(input)]() mutable {
                            // Release input arrays even on implementations that keep the callable alive with
                            // its future.
                            auto work = std::move(data);
                            return work.simplify();
                        }),
                        bytes);
}

std::pair<int, int> rpc::outfitLodLoad() {
    return shared().load();
}
