#include "photo.hpp"
#include "samples.hpp"

#include <raylib.h>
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
bool ready{};

bool save(int width) {
    if (series || work.valid() || (width != 0 && width != 1920 && width != 3840 && width != 7680))
        return false;
    try {
        auto frame = read();
        if (frame.width < 1 || frame.height < 1 || frame.width > 16384 || frame.height > 16384 ||
            size_t(frame.width) * frame.height > 40'000'000 ||
            frame.pixels.size() != size_t(frame.width) * frame.height * 4) return false;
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
        ready = false;
        clear();
        try {
            last = work.get();
        } catch (const std::exception&) {
            last = {};
        }
    }
    return {last.path, last.width, last.height, !last.jpeg.empty()};
}

// The reviewed JPEG stays in memory. The upload never reopens a user-editable file.
bool review(float x, float y, float w, float h) {
    if (series || work.valid() || last.jpeg.empty()) return false;
    if (!ready) {
        auto image = LoadImageFromMemory(".jpg", reinterpret_cast<const unsigned char*>(last.jpeg.data()),
                                         static_cast<int>(last.jpeg.size()));
        if (!IsImageValid(image)) return false;
        ImageFormat(&image, PIXELFORMAT_UNCOMPRESSED_R8G8B8A8);
        ready = prepare(static_cast<const unsigned char*>(image.data), image.width, image.height);
        UnloadImage(image);
    }
    if (ready) draw(x, y, w, h);
    return ready;
}
} // namespace

void bind(sol::state& lua) {
    auto archive = lua.create_named_table("pictures");
    archive.set_function("save", &save);
    archive.set_function("beginSamples", &begin);
    archive.set_function("shift", [] { return series ? series->shift() : std::pair{0.0f, 0.0f}; });
    archive.set_function("sample", &sample);
    archive.set_function("cancel", [] { series.reset(); });
    archive.set_function("busy", [] { return series.has_value() || work.valid(); });
    archive.set_function("result", &result);
    archive.set_function("review", &review);
    archive.set_function("attachment",
                         [] { return !series && !work.valid() && ready ? last.jpeg : std::string{}; });
}

void close() {
    series.reset();
    if (work.valid()) work = {};
    last = {};
    ready = false;
    clear();
}
} // namespace rpc::photo
