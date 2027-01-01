#include "outfit_lod.hpp"
#include <algorithm>
#include <cmath>
#include <condition_variable>
#include <deque>
#include <thread>

namespace {
using Task = std::packaged_task<std::vector<unsigned short>()>;

// Bound temporary CPU storage during arrival bursts. Full geometry remains valid at all distances.
class Queue {
    struct Entry {
        Task task;
        size_t bytes;
    };
    std::mutex mutex;
    std::condition_variable signal;
    std::deque<Entry> jobs;
    size_t pending{};
    bool done{}, busy{};
    std::thread worker{[this] {
        std::unique_lock lock(mutex);
        for (;;) {
            signal.wait(lock, [&] { return done || !jobs.empty(); });
            if (done) return;
            auto job = std::move(jobs.front());
            jobs.pop_front();
            pending -= job.bytes;
            busy = true;
            lock.unlock();
            job.task();
            lock.lock();
            busy = false;
        }
    }};

  public:
    ~Queue() {
        {
            std::lock_guard lock(mutex);
            done = true;
        }
        signal.notify_one();
        worker.join();
    }
    rpc::BodyLod submit(Task task, size_t bytes) {
        std::lock_guard lock(mutex);
        if (pending + bytes > 32 * 1024 * 1024) return {};
        auto future = task.get_future().share();
        jobs.push_back({std::move(task), bytes});
        pending += bytes;
        signal.notify_one();
        return future;
    }
    std::pair<int, int> load() {
        std::lock_guard lock(mutex);
        return {busy, static_cast<int>(jobs.size())};
    }
};

Queue& shared() {
    static Queue queue;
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
    return shared().submit(Task([data = std::move(input)]() mutable {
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
