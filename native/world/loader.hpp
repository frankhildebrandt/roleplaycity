#pragma once

#include "bytes.hpp"
#include "graphics/geometry.hpp"
#include "labels.hpp"
#include "part.hpp"

#include <atomic>
#include <chrono>
#include <condition_variable>
#include <deque>
#include <filesystem>
#include <memory>
#include <mutex>
#include <string>
#include <thread>
#include <unordered_map>
#include <vector>

namespace rpc::world {
// One mesh on its way from the disk. Lua asks for it, looks at it once per frame and uploads it.
class Job {
  public:
    enum State { waiting, ready, absent, dropped };

    Job(std::string name, uint32_t block, uint32_t part) : name(std::move(name)), block(block), part(part) {}
    State state() const { return progress.load(std::memory_order_acquire); }
    // Lua may keep the job for a while, but nobody collects its mesh any more.
    void drop() {
        answer(dropped);
        if (state() == ready) mesh.reset();
    }

    const std::string name;
    const uint32_t block, part;
    // Only the loader touches these until the job is ready.
    std::unique_ptr<Geometry> mesh;
    std::vector<float> numbers;

  private:
    friend class Loader;
    void answer(State state);
    std::atomic<State> progress{waiting};
};

// Reads baked meshes and rebuilds their vertices on a thread of its own. Nothing here ever waits for the baker.
class Loader {
  public:
    Loader(std::filesystem::path directory, const std::filesystem::path& shipped);
    Loader(const Loader&) = delete;
    Loader& operator=(const Loader&) = delete;
    ~Loader();

    std::shared_ptr<Job> request(std::string name, uint32_t block, uint32_t part);

  private:
    void run();
    uint64_t label(uint32_t block);
    bool load(Job& job);
    void rebuild(Job& job, const Bytes& data);
    void discard(const std::string& name);
    void provide(const Part& part);
    Part shared(uint64_t digest);
    Bytes fetch(const std::string& name, uint64_t label, uint32_t part);

    const std::filesystem::path directory;
    Labels labels;
    std::chrono::steady_clock::time_point nextLook{};
    std::unordered_map<int, uint64_t> plants;

    std::mutex mutex;
    std::condition_variable arrived;
    std::deque<std::shared_ptr<Job>> queue;
    bool closing = false;
    std::thread thread;
};
} // namespace rpc::world
