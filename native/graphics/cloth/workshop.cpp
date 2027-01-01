#include "workshop.hpp"
#include <algorithm>
namespace rpc::cloth {
Workshop::~Workshop() {
    {
        std::lock_guard lock(mutex);
        stopping = true;
    }
    signal.notify_one();
    worker.join();
}
std::shared_ptr<Job> Workshop::request(const Pattern& key, const std::string& name, bool priority) {
    auto job = std::make_shared<Job>();
    {
        std::lock_guard lock(mutex);
        Request request{key, name, job};
        if (priority)
            queue.push_front(std::move(request));
        else
            queue.push_back(std::move(request));
    }
    signal.notify_one();
    return job;
}
std::tuple<int, int, size_t, size_t> Workshop::load() {
    std::lock_guard lock(mutex);
    const auto waiting = std::ranges::count_if(queue, [](const Request& work) { return !work.owner.expired(); });
    return {busy, static_cast<int>(waiting), pieces, bytes};
}
// Only the worker reads its cache. Leave the size behind for load() while holding the lock.
void Workshop::rest() {
    busy = false;
    pieces = cache.size();
    bytes = cache.bytes();
}
void Workshop::run() {
    try {
        cache.warm();
    } catch (const std::exception&) { // Retry only the requested block and report errors through its job.
    }
    std::unique_lock lock(mutex);
    rest();
    for (;;) {
        signal.wait(lock, [&] { return stopping || !queue.empty(); });
        if (stopping) return;
        auto work = std::move(queue.front());
        queue.pop_front();
        auto job = work.owner.lock();
        if (!job) continue;
        busy = true;
        lock.unlock();
        try {
            job->promise.set_value(cache.get(work.key, work.name));
        } catch (...) {
            job->promise.set_exception(std::current_exception());
        }
        lock.lock();
        rest();
    }
}
} // namespace rpc::cloth
