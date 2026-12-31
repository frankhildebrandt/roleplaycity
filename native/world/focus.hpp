#pragma once

#include <iostream>
#include <mutex>
#include <optional>
#include <thread>
#include <utility>

namespace rpc::world {
// The game names the place that matters most, one "x z" per line. The end of the input means that the game has ended.
class Focus {
  public:
    // Reading blocks, so it happens on the side. The process ends without waiting for it.
    static Focus& input() {
        static auto* focus = new Focus;
        return *focus;
    }
    std::optional<std::pair<double, double>> place() {
        const std::lock_guard lock(mutex);
        return ended ? std::nullopt : std::optional(latest);
    }

  private:
    Focus() {
        std::thread([this] {
            double x, z;
            while (std::cin >> x >> z) {
                const std::lock_guard lock(mutex);
                latest = {x, z};
            }
            const std::lock_guard lock(mutex);
            ended = true;
        }).detach();
    }

    std::mutex mutex;
    std::pair<double, double> latest{};
    bool ended = false;
};
} // namespace rpc::world
