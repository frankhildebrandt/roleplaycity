#pragma once

#include <sol/forward.hpp>

// One picture of the running game for a support ticket. It never becomes a file and leaves the photos untouched.
namespace rpc::photo::snapshot {
void bind(sol::table& archive);
void empty();
} // namespace rpc::photo::snapshot
