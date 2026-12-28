#pragma once

#include <raylib.h>
#include <array>
#include <string_view>
#include <tuple>
#include <vector>

namespace rpc::tattoos {
constexpr int surfaces = 7;

constexpr int triangleCount(int body) { return body == 1 ? 52882 : 53416; }

struct Point {
    Vector3 position, normal;
    Vector2 uv;
    int weld;
};

struct Face {
    std::array<int, 3> corners;
};

struct Limb {
    Vector3 root, bend, end;
};

struct Map {
    std::vector<Point> points;
    std::vector<Face> faces;
    std::vector<std::vector<int>> adjacent;
    std::array<int, surfaces + 1> starts{};
    std::array<Limb, 2> arms, legs;
    Vector3 pelvis;

    explicit Map(int body);
    std::tuple<int, int, int> anchor(int part, Vector2 uv) const;
};

const Map& surface(int body);
int partIndex(std::string_view name);
} // namespace rpc::tattoos
