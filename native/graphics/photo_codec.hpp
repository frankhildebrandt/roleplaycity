#pragma once

#include <raylib.h>
#include <string>
#include <string_view>
#include <vector>

namespace rpc::photo {
constexpr int edge = 160;
constexpr int bytes = edge * edge / 2;

// Each 4 x 4 block stores two RGB565 endpoints and sixteen two-bit colour indices.
std::string encode(const Color* square, int side, bool flip);
std::vector<Color> decode(std::string_view data);
} // namespace rpc::photo
