#pragma once

namespace rpc {
enum class WindowFormat { unavailable, standard, msaa4 };

#ifdef __APPLE__
WindowFormat windowFormat();
#else
inline WindowFormat windowFormat() {
    return WindowFormat::msaa4;
}
#endif
} // namespace rpc
