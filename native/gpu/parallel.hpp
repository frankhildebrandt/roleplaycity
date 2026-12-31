#pragma once

#include <algorithm>
#include <atomic>
#include <cstddef>
#include <future>
#include <thread>
#include <vector>

namespace rpc::gpu {
// Call work with every index below count and leave one core to the thread that draws the loading picture.
// The first error reaches the caller after all workers have stopped.
template <class Work> void inParallel(size_t count, const Work& work) {
    std::atomic<size_t> next{0};
    const auto worker = [&] {
        for (size_t i; (i = next++) < count;)
            work(i);
    };
    const size_t cores = std::max(2u, std::thread::hardware_concurrency()) - 1;
    std::vector<std::future<void>> helpers;
    for (size_t i = 1; i < std::min(count, cores); ++i)
        helpers.push_back(std::async(std::launch::async, worker));
    worker();
    for (auto& helper : helpers)
        helper.get();
}
} // namespace rpc::gpu
