#pragma once

#include <sol/forward.hpp>

#include <cstdint>
#include <string>
#include <vector>

namespace rpc::photo {
struct Frame {
    int width{}, height{};
    std::vector<uint8_t> pixels;
};

struct Print {
    int width{}, height{};
    std::string path, jpeg;
};

Print encode(Frame frame, int outputWidth);
void bind(sol::state& lua);
void close();

// The graphics backend owns readback and the single review texture.
Frame read();
bool prepare(const unsigned char* pixels, int width, int height);
void draw(float x, float y, float w, float h);
void clear();
} // namespace rpc::photo
