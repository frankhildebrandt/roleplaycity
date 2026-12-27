#pragma once

#include <raylib.h>
#include <cstdint>

namespace rpc {
inline Color color(uint32_t argb) {
    return {static_cast<unsigned char>(argb >> 16), static_cast<unsigned char>(argb >> 8),
            static_cast<unsigned char>(argb), static_cast<unsigned char>(argb >> 24 ? argb >> 24 : 255)};
}
} // namespace rpc
