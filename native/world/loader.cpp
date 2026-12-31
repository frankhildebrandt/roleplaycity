#include "loader.hpp"
#include "block.hpp"
#include "digest.hpp"
#include "journal.hpp"
#include "names.hpp"
#include "shared.hpp"

#include <exception>
#include <stdexcept>
#include <system_error>
#include <utility>

namespace rpc::world {
void Job::drop() {
    auto expected = waiting;
    progress.compare_exchange_strong(expected, dropped);
}

Loader::Loader(std::filesystem::path root, std::filesystem::path release)
    : directory(std::move(root)), shipped(std::move(release)), thread([this] { run(); }) {}

Loader::~Loader() {
    {
        const std::lock_guard lock(mutex);
        closing = true;
    }
    arrived.notify_all();
    thread.join();
}

std::shared_ptr<Job> Loader::request(std::string name, uint32_t block, uint32_t part) {
    auto job = std::make_shared<Job>(std::move(name), block, part);
    {
        const std::lock_guard lock(mutex);
        queue.push_back(job);
    }
    arrived.notify_one();
    return job;
}

void Loader::wait(const Job& job) {
    std::unique_lock lock(mutex);
    finished.wait(lock, [&] { return job.state() != Job::waiting; });
}

void Loader::run() {
    label(0); // compare the sources while the game itself is still loading
    std::unique_lock lock(mutex);
    while (true) {
        arrived.wait(lock, [&] { return closing || !queue.empty(); });
        if (closing) return;
        const auto job = std::move(queue.front());
        queue.pop_front();
        lock.unlock();
        if (job->state() == Job::waiting) {
            const auto result = load(*job) ? Job::ready : Job::absent;
            auto expected = Job::waiting;
            job->progress.compare_exchange_strong(expected, result, std::memory_order_release);
        }
        lock.lock();
        finished.notify_all();
    }
}

// The index of the release knows every block. Without a matching one, trust what the baker has checked so far.
uint64_t Loader::label(uint32_t block) {
    const auto now = std::chrono::steady_clock::now();
    if (!index && now >= nextLook) {
        nextLook = now + std::chrono::seconds(2);
        if (!index.open(shipped)) index.open(directory / names::index);
    }
    return index.label(block);
}

// A damaged file makes room for a new one. The game builds its content itself in the meantime.
Bytes Loader::fetch(const std::string& name, uint64_t expected, uint32_t part) {
    const auto path = directory / name;
    Bytes data;
    const auto result = Block::read(path, expected, part, data);
    if (result == Block::Result::found) return data;
    if (result == Block::Result::damaged) {
        std::error_code error;
        std::filesystem::remove(path, error);
    }
    throw std::runtime_error("Missing world block");
}

Part Loader::shared(uint64_t digest) {
    const Part part(fetch(names::shared(digest), digest, 0));
    provide(part);
    return part;
}

// Get everything that a part refers to. Each thread keeps its own models. Replace a plant whose shape has changed.
void Loader::provide(const Part& part) {
    for (const auto digest : part.models)
        if (!shared::provided(digest)) shared::provide(digest, shared(digest));
    for (const auto& [key, digest] : part.plants) {
        auto& known = plants[key];
        if (known == digest) continue;
        const auto model = shared(digest);
        Geometry::clearPlant(key);
        known = 0;
        Geometry plant;
        replay(plant, model.calls);
        if (!Geometry::planted(key)) throw std::runtime_error("Missing plant");
        known = digest;
    }
}

bool Loader::load(Job& job) {
    try {
        const auto expected = label(job.block);
        if (!expected) return false;
        const auto data = fetch(names::block(job.name), expected, job.part);
        if (data.empty()) {
            job.mesh = std::make_unique<Geometry>();
            return true;
        }
        Part part(data);
        provide(part);
        auto mesh = std::make_unique<Geometry>();
        replay(*mesh, part.calls);
        mesh->prepare();
        job.mesh = std::move(mesh);
        job.numbers = std::move(part.numbers);
        return true;
    } catch (const std::exception&) {
        return false;
    }
}
} // namespace rpc::world
