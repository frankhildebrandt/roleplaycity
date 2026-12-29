#pragma once

#include <sol/sol.hpp>
#ifdef RPC_GPU
#include "gpu/paint.hpp"
#endif

namespace rpc {
#ifdef RPC_GPU
void bindPhoto(sol::table& overlay, const std::shared_ptr<gpu::Painter>& painter);
#else
void bindPhoto(sol::table& overlay);
#endif
} // namespace rpc
