#include "workshop.hpp"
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
void Workshop::run() {
    try {
        cache.warm();
    } catch (const std::exception&) { // Retry only the requested block and report errors through its job.
    }
    std::unique_lock lock(mutex);
    for (;;) {
        signal.wait(lock, [&] { return stopping || !queue.empty(); });
        if (stopping) return;
        auto work = std::move(queue.front());
        queue.pop_front();
        auto job = work.owner.lock();
        if (!job) continue;
        lock.unlock();
        try {
            job->promise.set_value(cache.get(work.key, work.name));
        } catch (...) {
            job->promise.set_exception(std::current_exception());
        }
        lock.lock();
    }
}
} // namespace rpc::cloth
