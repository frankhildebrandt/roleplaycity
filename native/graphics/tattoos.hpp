#pragma once

#include <raylib.h>
#include <string_view>

namespace rpc {
// Paint the freshly loaded RGB or RGBA skin before upload and mipmap generation.
void applyTattoos(Image& image, int body, std::string_view code);
} // namespace rpc
