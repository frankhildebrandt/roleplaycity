#pragma once

namespace rpc {
#ifdef __APPLE__
void setApplicationIcon();
#else
inline void setApplicationIcon() {}
#endif
} // namespace rpc
