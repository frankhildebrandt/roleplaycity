#include "ink_loader.hpp"

#include <algorithm>
#include <stdexcept>
#include <utility>

namespace rpc {
InkLoader::InkLoader() : worker(&InkLoader::run, this) {}

InkLoader::~InkLoader() {
    {
        std::lock_guard lock(mutex);
        stopping = true;
    }
    signal.notify_one();
    worker.join();
}

void InkLoader::append(int id, std::string page) {
    {
        std::lock_guard lock(mutex);
        auto& job = active[id];
        if (!job) job = std::make_shared<Job>();
        queue.push_back({job, std::move(page)});
        ++job->pending;
    }
    signal.notify_one();
}

// Queued work holds weak references. A new player in this slot always gets a fresh canvas.
void InkLoader::cancel(int id) {
    std::lock_guard lock(mutex);
    active.erase(id);
}

std::unique_ptr<InkCanvas> InkLoader::take(int id) {
    std::lock_guard lock(mutex);
    const auto it = active.find(id);
    if (it == active.end() || it->second->pending) return {};
    auto job = std::move(it->second);
    active.erase(it);
    if (job->failure) std::rethrow_exception(job->failure);
    return std::move(job->canvas);
}

std::pair<int, int> InkLoader::load() {
    std::lock_guard lock(mutex);
    const auto waiting = std::ranges::count_if(queue, [](const Batch& batch) { return !batch.owner.expired(); });
    return {busy, static_cast<int>(waiting)};
}

// Only CPU images and the immutable bind mesh are used here. GPU uploads stay on the main thread.
void InkLoader::run() {
    std::unique_lock lock(mutex);
    for (;;) {
        signal.wait(lock, [this] { return stopping || !queue.empty(); });
        if (stopping) return;
        auto batch = std::move(queue.front());
        queue.pop_front();
        auto job = batch.owner.lock();
        if (!job) continue;
        busy = true;
        lock.unlock();
        try {
            if (!job->canvas) job->canvas = std::make_unique<InkCanvas>();
            if (!job->failure && !job->canvas->append(batch.page))
                throw std::runtime_error("Invalid tattoo page");
        } catch (...) {
            job->failure = std::current_exception();
        }
        lock.lock();
        busy = false;
        --job->pending;
    }
}
} // namespace rpc
