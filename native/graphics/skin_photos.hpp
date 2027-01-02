#pragma once

#include "gpu/mesh_image.hpp"
#include <algorithm>
#include <chrono>
#include <future>
#include <map>
#include <memory>
#include <string>
#include <utility>

namespace rpc {
// The render thread owns the queue. Workers only decode independent images.
class SkinPhotos {
    struct Photo {
        std::future<std::unique_ptr<MeshImage>> pixels;
        bool wanted = true;
        bool ready() const { return pixels.wait_for(std::chrono::seconds(0)) == std::future_status::ready; }
    };
    std::map<std::string, Photo> pending;

    // Keep room for both pairs, but stagger the fourth JPEG's decoder scratch buffers.
    bool full() const {
        return pending.size() >= 4 ||
               (pending.size() == 3 && std::none_of(pending.begin(), pending.end(),
                                                    [](const auto& job) { return job.second.ready(); }));
    }

  public:
    // One face and one body photograph per arrival. Requests for the same file share the decoded pixels.
    bool prepare(const std::string& path) {
        if (auto it = pending.find(path); it != pending.end()) {
            it->second.wanted = true;
            return it->second.ready();
        }
        if (full()) return false;
        // The GPU only takes four channels. Widen the pixels here instead of during the upload.
        auto task = std::async(std::launch::async, [path] {
            auto photo = std::make_unique<MeshImage>(LoadImage(path.c_str()));
            if (IsImageValid(photo->image)) ImageFormat(&photo->image, PIXELFORMAT_UNCOMPRESSED_R8G8B8A8);
            return photo;
        });
        pending.emplace(path, Photo{std::move(task)});
        return false;
    }

    // Drop abandoned photographs after the last request of the frame. Never wait on a running decoder.
    size_t trim() {
        for (auto it = pending.begin(); it != pending.end();) {
            auto& photo = it->second;
            if (!std::exchange(photo.wanted, false) && photo.ready())
                it = pending.erase(it);
            else
                ++it;
        }
        return pending.size();
    }

    // Photographs being decoded and decoded ones that no outfit has taken yet.
    std::pair<int, int> load() const {
        const auto decoded = static_cast<int>(std::ranges::count_if(
            pending, [](const auto& job) { return job.second.ready(); }));
        return {static_cast<int>(pending.size()) - decoded, decoded};
    }

    Image take(const std::string& path) {
        auto job = pending.extract(path);
        if (job.empty()) return LoadImage(path.c_str());
        return std::exchange(job.mapped().pixels.get()->image, Image{});
    }
};
} // namespace rpc
