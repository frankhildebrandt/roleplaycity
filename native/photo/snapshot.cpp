#include "snapshot.hpp"
#include "develop.hpp"

#include <sol/sol.hpp>

#include <chrono>
#include <future>
#include <string>
#include <utility>

namespace rpc::photo::snapshot {
namespace {
std::future<Proof> work;
Proof proof;

Proof shrink(Frame frame) {
    toRGB(frame);
    return prove(fit(frame, 1920, 1080), {});
}

// Read the finished frame now and compress it off the render thread. A new picture replaces the previous one.
bool take() {
    if (work.valid()) return false;
    empty();
    try {
        auto frame = read();
        if (frame.width < 1 || frame.height < 1 || frame.pixels.size() != size_t(frame.width) * frame.height * 4)
            return false;
        work = std::async(std::launch::async, shrink, std::move(frame));
        return true;
    } catch (const std::exception&) {
        return false;
    }
}

// Whether the picture is still in work, then its JPEG. An empty one means failure.
std::pair<bool, std::string> result() {
    if (work.valid()) {
        if (work.wait_for(std::chrono::seconds(0)) != std::future_status::ready) return {true, {}};
        try {
            proof = work.get();
        } catch (const std::exception&) {
            proof = {};
        }
    }
    return {false, proof.jpeg};
}

bool show(float x, float y, float w, float h) {
    if (work.valid() || proof.jpeg.empty()) return false;
    if (!prepared(Slot::snapshot) && !prepare(Slot::snapshot, proof.image)) return false;
    draw(Slot::snapshot, x, y, w, h);
    return true;
}
} // namespace

void bind(sol::table& archive) {
    archive.set_function("snapshot", &take);
    archive.set_function("snapshotResult", &result);
    archive.set_function("drawSnapshot", &show);
    archive.set_function("dropSnapshot", &empty);
}

void empty() {
    if (work.valid()) work = {};
    proof = {};
    clear(Slot::snapshot);
}
} // namespace rpc::photo::snapshot
