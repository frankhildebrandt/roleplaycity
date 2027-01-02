#include "darkroom.hpp"
#include "samples.hpp"
#include "snapshot.hpp"

#include <sol/sol.hpp>

#include <chrono>
#include <future>
#include <optional>
#include <utility>

namespace rpc::photo {
namespace {
// Encoding takes place off the render thread. A job owns its pixel data and
// cannot read the screen again or reuse an earlier photo on failure.
std::future<Print> work;
std::optional<Samples> series;
Print last;
bool shareable{};

bool save(int width) {
    if (series || work.valid() || (width != 0 && width != 1920 && width != 3840 && width != 7680))
        return false;
    try {
        auto frame = read();
        if (frame.width < 1 || frame.height < 1 || frame.width > 16384 || frame.height > 16384 ||
            size_t(frame.width) * frame.height > 40'000'000 ||
            frame.pixels.size() != size_t(frame.width) * frame.height * 4)
            return false;
        work = std::async(std::launch::async, encode, std::move(frame), width);
        return true;
    } catch (const std::exception&) {
        return false;
    }
}

std::pair<int, int> begin(int width, int factor) {
    if (series || work.valid() || (width != 1920 && width != 3840 && width != 7680)) return {};
    const int stride = width == 7680 ? 2 : 1;
    const int target = width / stride;
    try {
        series.emplace(target, target * 9 / 16, stride, factor);
        return {target, series->count()};
    } catch (const std::exception&) {
        return {};
    }
}

// Never publish a partial image, even if a resize or device failure interrupts the readback.
bool sample() {
    if (!series) return false;
    try {
        if (series->add(read())) {
            if (!series->complete()) return true;
            auto image = series->take();
            series.reset();
            work = std::async(std::launch::async, encode, std::move(image), 0);
            return true;
        }
    } catch (const std::exception&) {
    }
    series.reset();
    return false;
}

std::tuple<std::string, int, int, bool> result() {
    if (work.valid()) {
        if (work.wait_for(std::chrono::seconds(0)) != std::future_status::ready) return {"", 0, 0, false};
        darkroom::empty();
        shareable = false;
        try {
            last = work.get();
            shareable = !last.proof.jpeg.empty();
            darkroom::load(last.path, std::move(last.small), std::move(last.proof));
        } catch (const std::exception&) {
            last = {};
        }
    }
    return {last.path, last.width, last.height, shareable};
}
} // namespace

void bind(sol::state& lua) {
    auto archive = lua.create_named_table("pictures");
    archive.set_function("save", &save);
    archive.set_function("beginSamples", &begin);
    archive.set_function("shift", [] { return series ? series->shift() : std::pair{0.0f, 0.0f}; });
    archive.set_function("sample", &sample);
    archive.set_function("cancel", [] { series.reset(); });
    archive.set_function("result", &result);
    // A capture that is under way hides the previous photo.
    const auto busy = [] { return series.has_value() || work.valid(); };
    archive.set_function("busy", busy);
    archive.set_function("review", [busy](float x, float y, float w, float h, sol::optional<bool> original) {
        return !busy() && darkroom::review(x, y, w, h, original.value_or(false));
    });
    archive.set_function("attachment", [busy] { return busy() ? std::string{} : darkroom::attachment(); });
    darkroom::bind(archive);
    snapshot::bind(archive);
}

void close() {
    series.reset();
    if (work.valid()) work = {};
    last = {};
    darkroom::empty();
    snapshot::empty();
}
} // namespace rpc::photo
