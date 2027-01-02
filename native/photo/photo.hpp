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

struct Recipe;

// The copy for sharing and its decoded pixels with four bytes each, so the screen shows what is sent.
struct Proof {
    std::string jpeg;
    Frame image;
};

struct Print {
    int width{}, height{};
    std::string path;
    Frame small;
    Proof proof;
};

Print encode(Frame frame, int outputWidth);
Frame crop(const Frame& input, int width, int height);
Frame fit(const Frame& input, int width, int height);
Proof prove(Frame small, const Recipe& recipe);
std::string keep(const std::string& original, const Recipe& recipe, const std::string& suffix);
void toRGB(Frame& frame);
void bind(sol::state& lua);
void close();

// The graphics backend owns readback and the textures of the review.
enum class Slot { original, version, samples, snapshot, count };
Frame read();
bool prepare(Slot slot, const Frame& image);
bool prepared(Slot slot);
void draw(Slot slot, float x, float y, float w, float h, float top = 0, float bottom = 1);
void clear(Slot slot);
} // namespace rpc::photo
