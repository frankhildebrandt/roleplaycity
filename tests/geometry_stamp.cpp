#include "graphics/geometry.hpp"
#include "graphics/layers.hpp"
#include "modules.hpp"
#include <sol/sol.hpp>

#include <algorithm>
#include <chrono>
#include <iostream>
#include <stdexcept>
#include <string>
#include <string_view>
#include <tuple>
#include <utility>

namespace rpc {
// Inspect the real staging buffers without exposing them to games or opening a window.
struct GeometryProbe {
    static auto layers(const Geometry& g) {
        auto grid = g.gridIndices;
        auto order = grid.finish(g.vertexCount());
        auto secondary = g.secondary;
        if (!secondary.empty()) secondary.resize(g.vertexCount());
        const auto sizes = arrange(order, g.colors, secondary, g.sway > 0);
        return std::pair(std::move(order), sizes);
    }

    static auto compare(const Geometry& a, const Geometry& b) {
        for (const auto* g : {&a, &b})
            if (g->bytes() || g->colors.size() != g->vertexCount() || g->normals.size() != g->vertexCount())
                throw std::runtime_error("Expected a complete mesh in CPU staging");
        if (a.vertexCount() != b.vertexCount() || a.triangles() != b.triangles() || layers(a) != layers(b))
            throw std::runtime_error("Different triangle count or layer order");
        if (a.uv != b.uv || a.secondary != b.secondary || a.sway != b.sway)
            throw std::runtime_error("Changed texture coordinates or sway");
        float distance = 0, normal = 0;
        for (std::size_t i = 0; i < a.vertexCount(); ++i) {
            const auto d = Vector3Distance(a.vertices[i], b.vertices[i]);
            const auto n = Vector3Distance(a.normals[i], b.normals[i]);
            if (!ColorIsEqual(a.colors[i], b.colors[i]))
                throw std::runtime_error("Different colour or material at vertex " + std::to_string(i));
            if (!(d <= 4e-6f && n <= 0.001f))
                throw std::runtime_error("Different vertex " + std::to_string(i) + " with position error " +
                                         std::to_string(d) + " and normal error " + std::to_string(n));
            distance = std::max(distance, d);
            normal = std::max(normal, n);
        }
        return std::tuple(distance, normal);
    }

    static std::size_t bytes(const Geometry& g) {
        return sizeof(Vector3) * (g.vertices.capacity() + g.normals.capacity()) +
               sizeof(Vector2) * (g.uv.capacity() + g.secondary.capacity()) +
               sizeof(Color) * g.colors.capacity();
    }
};
} // namespace rpc

int main(int argc, char** argv) {
    sol::state lua;
    lua.open_libraries();
    rpc::bindGeometry(lua);
    lua.set_function("compare", &rpc::GeometryProbe::compare);
    lua.set_function("storage", &rpc::GeometryProbe::bytes);
    lua.set_function("now", [] {
        return std::chrono::duration<double>(std::chrono::steady_clock::now().time_since_epoch()).count();
    });
    if (argc > 1 && std::string_view(argv[1]) == "benchmark")
        lua["benchmark"] = argc > 2 ? argv[2] : "east";
    auto result = lua.safe_script_file("tests/geometry_stamp.lua", sol::script_pass_on_error);
    if (result.valid()) return 0;
    const sol::error error = result;
    std::cerr << error.what() << '\n';
    return 1;
}
