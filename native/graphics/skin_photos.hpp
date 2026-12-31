#pragma once

#include "gpu/mesh_image.hpp"
#include <chrono>
#include <future>
#include <map>
#include <memory>
#include <string>
#include <utility>

namespace rpc {
// The render thread owns the queue. Workers only decode independent JPEGs.
class SkinPhotos {
    struct Photo {
        std::future<std::unique_ptr<MeshImage>> pixels;
        size_t used;
        bool ready() const {
            return pixels.wait_for(std::chrono::seconds(0)) == std::future_status::ready;
        }
    };
    std::map<std::string, Photo> pending;
    size_t sequence{};

  public:
    // Two nearby figures need at most four photographs. Retiring a running future would stall the frame.
    bool prepare(const std::string& path) {
        if (auto it = pending.find(path); it != pending.end()) {
            it->second.used = ++sequence;
            return it->second.ready();
        }
        if (pending.size() >= 4) {
            auto oldest = pending.end();
            for (auto it = pending.begin(); it != pending.end(); ++it)
                if (oldest == pending.end() || it->second.used < oldest->second.used) oldest = it;
            if (!oldest->second.ready()) return false;
            pending.erase(oldest);
        }
        auto task = std::async(std::launch::async, [path] {
            return std::make_unique<MeshImage>(LoadImage(path.c_str()));
        });
        pending.emplace(path, Photo{std::move(task), ++sequence});
        return false;
    }

    Image take(const std::string& path) {
        auto job = pending.extract(path);
        if (job.empty()) return LoadImage(path.c_str());
        return std::exchange(job.mapped().pixels.get()->image, Image{});
    }
};
} // namespace rpc
