#pragma once

#include "graphics/ink_canvas.hpp"
#include "graphics/ink_mesh.hpp"
#include <raymath.h>
#include <algorithm>
#include <cmath>
#include <stdexcept>

namespace fixture {
using namespace rpc::tattoos;
using rpc::InkCanvas;
using Pixels = std::vector<Color>;
constexpr int side = InkCanvas::side;
constexpr std::array<int, 24> bands{65,  69,  122, 127, 131, 132, 235, 236,
                                    237, 238, 239, 240, 241, 242, 243, 244,
                                    341, 342, 343, 344, 345, 346, 347, 348};

inline void check(bool valid, const char* message) {
    if (!valid) throw std::runtime_error(message);
}

// Encode catalogue numbers independently of the native decoder.
inline std::string code(int id, int body, int face, int mm, int rotation, int dye = 9, int u = 1365,
                        int v = 1365, int strength = 100) {
    constexpr std::string_view alphabet = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-_";
    std::string result(14, '0');
    auto write = [&](int pos, int n, int digits) {
        while (digits > 0) {
            result[pos + --digits] = alphabet[n % 64];
            n /= 64;
        }
    };
    const int index = (id - 1) % 320, block = (id - 1) / 320;
    write(0, index, 1);
    write(1, index / 64 * 12 + dye, 1);
    write(2, mm, 2);
    write(4, rotation + 1024 * block, 2);
    write(6, body + 3 * ((100 - strength) / 5), 1);
    write(7, face, 3);
    write(10, u, 2);
    write(12, v, 2);
    return result;
}

inline Pixels render(const std::string& page, Color skin = WHITE) {
    InkCanvas canvas;
    check(canvas.append(page), "Rejected test placement");
    Pixels pixels(side * side, skin);
    canvas.compose({pixels.data(), side, side, 1, PIXELFORMAT_UNCOMPRESSED_R8G8B8A8});
    return pixels;
}

inline Vector3 center(const Map& map, int id) {
    const auto [a, b, c] = map.faces[id].corners;
    return (map.points[a].position + map.points[b].position + map.points[c].position) / 3;
}

inline int closest(const Map& map, int part, Vector3 target) {
    int index = -1;
    float best = 100;
    for (int id = map.starts[part]; id < map.starts[part + 1]; ++id) {
        const float distance = Vector3DistanceSqr(center(map, id), target);
        if (distance < best) {
            best = distance;
            index = id;
        }
    }
    check(index >= 0, "Missing test mesh");
    return index;
}

// Sample the final 2048px texture using the GPU's normalised texel-centre convention.
inline Vector3 sample(const Pixels& pixels, Vector2 uv) {
    const auto xy = uv * side - Vector2{0.5f, 0.5f};
    const int x = int(xy.x), y = int(xy.y);
    check(x >= 0 && y >= 0 && x + 1 < side && y + 1 < side, "Invalid skin UV");
    auto at = [&](int i, int j) {
        const auto p = pixels[j * side + i];
        return Vector3{float(p.r), float(p.g), float(p.b)};
    };
    return Vector3Lerp(Vector3Lerp(at(x, y), at(x + 1, y), xy.x - x),
                       Vector3Lerp(at(x, y + 1), at(x + 1, y + 1), xy.x - x), xy.y - y);
}
} // namespace fixture
