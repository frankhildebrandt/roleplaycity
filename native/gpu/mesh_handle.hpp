#pragma once

#include "display.hpp"

#include <list>
#include <memory>
#include <utility>

namespace rpc::gpu {
// A Lua owner may survive the window. Keep stable slots so shutdown can empty every live handle.
template <class T, auto release> class MeshHandle {
    struct Drop {
        void operator()(T* value) const {
            if (auto* gpu = device()) release(gpu, value);
        }
    };
    using Owner = std::unique_ptr<T, Drop>;
    static inline std::list<Owner> live;
    typename std::list<Owner>::iterator slot = live.end();

  public:
    MeshHandle() = default;
    explicit MeshHandle(T* value) : slot(live.insert(live.end(), Owner(value))) {}
    MeshHandle(MeshHandle&& other) noexcept : slot(std::exchange(other.slot, live.end())) {}
    MeshHandle& operator=(MeshHandle other) noexcept {
        std::swap(slot, other.slot);
        return *this;
    }
    ~MeshHandle() {
        if (slot != live.end()) live.erase(slot);
    }

    T* get() const { return slot == live.end() ? nullptr : slot->get(); }
    static void shutdown() {
        for (auto& handle : live)
            handle.reset();
    }
};

using MeshTexture = MeshHandle<SDL_GPUTexture, SDL_ReleaseGPUTexture>;
using MeshStorage = MeshHandle<SDL_GPUBuffer, SDL_ReleaseGPUBuffer>;
} // namespace rpc::gpu
