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
    : directory(std::move(root)), labels(std::move(release), directory / names::index), thread([this] { run(); }) {}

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
    }
}

// The baker may start or replace its index at any time, so look for it now and then.
uint64_t Loader::label(uint32_t block) {
    const auto now = std::chrono::steady_clock::now();
    if (now >= nextLook) {
        nextLook = now + std::chrono::seconds(2);
        labels.look();
    }
    return labels.of(block);
}

// A damaged file makes room for a new one. The game builds its content itself in the meantime.
void Loader::discard(const std::string& name) {
    std::error_code error;
    std::filesystem::remove(directory / name, error);
}

Bytes Loader::fetch(const std::string& name, uint64_t expected, uint32_t part) {
    Bytes data;
    const auto result = Block::read(directory / name, expected, part, data);
    if (result == Block::Result::found) return data;
    if (result == Block::Result::damaged) discard(name);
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

// Rebuild the vertices of a job from its notes.
void Loader::rebuild(Job& job, const Bytes& data) {
    auto mesh = std::make_unique<Geometry>();
    if (!data.empty()) {
        Part part(data);
        provide(part);
        replay(*mesh, part.calls);
        mesh->prepare();
        job.numbers = std::move(part.numbers);
    }
    job.mesh = std::move(mesh);
}

// A block whose models are missing goes as well. The next baker only looks at the blocks and then restores both.
bool Loader::load(Job& job) {
    const auto name = names::block(job.name);
    try {
        const auto expected = label(job.block);
        if (!expected) return false;
        const auto data = fetch(name, expected, job.part);
        try {
            rebuild(job, data);
            return true;
        } catch (const std::exception&) {
            discard(name);
        }
    } catch (const std::exception&) {
    }
    return false;
}
} // namespace rpc::world
