#pragma once

#include <chrono>
#include <functional>
#include <future>
#include <utility>

namespace rpc::gpu {
// The future also joins when drawing fails, before any referenced scene resources can be destroyed.
template <class Build> void prepare(const std::function<void()>& redraw, Build build) {
    if (!redraw) return build();
    auto job = std::async(std::launch::async, std::move(build));
    while (job.wait_for(std::chrono::milliseconds(32)) != std::future_status::ready)
        redraw();
    job.get();
}
} // namespace rpc::gpu
