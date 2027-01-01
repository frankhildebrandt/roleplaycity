#pragma once

#include "ink_canvas.hpp"

#include <condition_variable>
#include <deque>
#include <exception>
#include <mutex>
#include <thread>
#include <unordered_map>
#include <utility>

namespace rpc {
// The worker owns the pixels until take() returns them to the render thread.
class InkLoader {
  public:
    InkLoader();
    ~InkLoader();
    void append(int id, std::string page);
    void cancel(int id);
    std::unique_ptr<InkCanvas> take(int id);
    // Pages being painted and pages still waiting, without those of cancelled figures.
    std::pair<int, int> load();

  private:
    struct Job {
        std::unique_ptr<InkCanvas> canvas;
        std::exception_ptr failure;
        size_t pending{};
    };
    struct Batch {
        std::weak_ptr<Job> owner;
        std::string page;
    };

    std::unordered_map<int, std::shared_ptr<Job>> active;
    std::deque<Batch> queue;
    std::mutex mutex;
    std::condition_variable signal;
    bool stopping{}, busy{};
    std::thread worker;

    void run();
};
} // namespace rpc
