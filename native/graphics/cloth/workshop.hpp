#pragma once
#include "mesh.hpp"
#include <condition_variable>
#include <deque>
#include <future>
#include <thread>
#include <tuple>

namespace rpc::cloth {
class Job {
    friend class Workshop;
    std::promise<Result> promise;
    std::shared_future<Result> future = promise.get_future();

  public:
    bool ready() const { return future.wait_for(std::chrono::seconds(0)) == std::future_status::ready; }
    const cgltf_mesh& mesh() const { return future.get()->mesh; }
};

// The render thread only exchanges requests and immutable results with the worker.
class Workshop {
    struct Request {
        Pattern key;
        std::string name;
        std::weak_ptr<Job> owner;
    };
    Cache cache;
    std::mutex mutex;
    std::condition_variable signal;
    std::deque<Request> queue;
    bool stopping = false, busy = true;
    size_t pieces = 0, bytes = 0;
    std::thread worker;
    void run();
    void rest();

  public:
    explicit Workshop(std::filesystem::path root) : cache(std::move(root)), worker(&Workshop::run, this) {}
    ~Workshop();
    std::shared_ptr<Job> request(const Pattern&, const std::string& name, bool priority);
    // Jobs at work and waiting, then the pieces and bytes the cache held after the last one.
    std::tuple<int, int, size_t, size_t> load();
};
} // namespace rpc::cloth
