#pragma once

#include <condition_variable>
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
    // Wait for the first line. Until then the game is busy with itself.
    std::optional<std::pair<double, double>> place() {
        std::unique_lock lock(mutex);
        arrived.wait(lock, [&] { return ended || latest; });
        return ended ? std::nullopt : latest;
    }
    bool over() {
        const std::lock_guard lock(mutex);
        return ended;
    }

  private:
    Focus() {
        std::thread([this] {
            double x, z;
            while (std::cin >> x >> z) {
                const std::lock_guard lock(mutex);
                latest = {x, z};
                arrived.notify_all();
            }
            const std::lock_guard lock(mutex);
            ended = true;
            arrived.notify_all();
        }).detach();
    }

    std::mutex mutex;
    std::condition_variable arrived;
    std::optional<std::pair<double, double>> latest;
    bool ended = false;
};
} // namespace rpc::world
