#pragma once
#include <condition_variable>
#include <cstddef>
#include <deque>
#include <future>
#include <limits>
#include <mutex>
#include <thread>
#include <utility>

namespace rpc {
// One thread that works off independent CPU tasks in their order. A full queue returns an invalid future, which bounds
// temporary storage during arrival bursts.
template <class Result> class Worker {
  public:
    using Task = std::packaged_task<Result()>;

  private:
    struct Entry {
        Task task;
        std::size_t bytes;
    };
    std::size_t limit;
    std::mutex mutex;
    std::condition_variable signal;
    std::deque<Entry> jobs;
    std::size_t pending{};
    bool done{}, busy{};
    std::thread thread{[this] {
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
    explicit Worker(std::size_t limit = std::numeric_limits<std::size_t>::max()) : limit(limit) {}
    ~Worker() {
        {
            std::lock_guard lock(mutex);
            done = true;
        }
        signal.notify_one();
        thread.join();
    }
    std::shared_future<Result> submit(Task task, std::size_t bytes = 0) {
        std::lock_guard lock(mutex);
        if (pending + bytes > limit) return {};
        auto future = task.get_future().share();
        jobs.push_back({std::move(task), bytes});
        pending += bytes;
        signal.notify_one();
        return future;
    }
    // Tasks at work and tasks still waiting.
    std::pair<int, int> load() {
        std::lock_guard lock(mutex);
        return {busy, static_cast<int>(jobs.size())};
    }
};
} // namespace rpc
