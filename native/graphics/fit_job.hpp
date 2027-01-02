#pragma once
#include "worker.hpp"
#include <chrono>
#include <functional>
#include <memory>

namespace rpc {
// Something a figure needs, prepared beside the frames. The work must own or share all its input and may touch neither
// Lua nor the GPU. All jobs of one kind share a thread and run in their order.
template <class Result> class FitJob {
    using Shared = std::shared_ptr<Result>;
    std::shared_future<Shared> result;

  public:
    using Work = std::function<Shared()>;
    explicit FitJob(Work work) {
        static Worker<Shared> worker;
        result = worker.submit(typename Worker<Shared>::Task(std::move(work)));
    }
    bool ready() const { return result.wait_for(std::chrono::seconds(0)) == std::future_status::ready; }
    // Wait for the work if need be and pass on its error.
    Shared get() const { return result.get(); }
};
} // namespace rpc
