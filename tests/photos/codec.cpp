#include "graphics/photo_codec.hpp"

#include <algorithm>
#include <cmath>
#include <stdexcept>

namespace {
void check(bool valid) {
    if (!valid) throw std::runtime_error("Invalid photograph");
}

bool matches(Color a, Color b) {
    return std::abs(a.r - b.r) <= 5 && std::abs(a.g - b.g) <= 3 && std::abs(a.b - b.b) <= 5 && a.a == 255;
}
} // namespace

int main() {
    using namespace rpc::photo;
    constexpr int size = 3 * edge;
    constexpr Color sky{34, 96, 182, 0}, street{199, 61, 43, 40};
    std::vector<Color> image(size * size, sky);
    std::fill(image.begin() + size * size / 2, image.end(), street);
    const auto data = encode(image.data(), size, false);
    check(data.size() == 12800);
    auto print = decode(data);
    check(print.size() == 160 * 160);
    for (size_t i = 0; i < print.size(); ++i)
        check(matches(print[i], i < print.size() / 2 ? sky : street));
    auto inverted = decode(encode(image.data(), size, true));
    check(matches(inverted.front(), street) && matches(inverted.back(), sky));
    check(decode(data.substr(1)).empty() && decode(data + "x").empty());
    check(encode(nullptr, size, false).empty() && encode(image.data(), 0, true).empty());
    check(encode(image.data(), 8193, false).empty());
    for (int i = 0; i < 256; ++i) {
        auto pixels = decode(std::string(bytes, char(i)));
        check(pixels.size() == edge * edge);
        check(std::all_of(pixels.begin(), pixels.end(), [](Color c) { return c.a == 255; }));
    }
}
