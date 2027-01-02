// Search the scenery for faces that flicker or cut each other, without a window or a graphics device.
// The Lua side in this directory walks the island and decides what to look at, see docs/ueberlappungen.md.
#include "scan.hpp"
#include "graphics/geometry.hpp"
#include "modules.hpp"

#include <sol/sol.hpp>

#include <chrono>
#include <filesystem>
#include <iostream>
#include <thread>
#include <unordered_map>

namespace rpc {
// Read the staging buffers of a mesh instead of uploading them.
struct GeometryProbe {
    // Glass, water, sky and glazing bars blend with whatever lies behind them.
    static bool blends(unsigned char tag) {
        return tag == 0x3e || tag == 0x03 || tag == 0x06 || tag == 0x07 || tag == 0x08;
    }

    // Every part begins at the vertex that the drawing call has started with.
    static overlaps::Shape faces(const Geometry& g, const std::vector<std::size_t>& starts) {
        overlaps::Shape mesh;
        mesh.faces.reserve(g.vertexCount() / 3);
        for (std::size_t i = 0; i + 2 < g.vertexCount(); i += 3) {
            while (mesh.parts < starts.size() && starts[mesh.parts] <= i) ++mesh.parts;
            // Leaves, cloth, weather and joints carry a negative mark. They move or are only painted on.
            if (blends(g.colors[i].a) || (i < g.secondary.size() && g.secondary[i].y < 0)) continue;
            mesh.faces.push_back({{g.vertices[i], g.vertices[i + 1], g.vertices[i + 2]}, g.colors[i], mesh.parts, false});
        }
        mesh.parts = uint32_t(starts.size()) + 1;
        return mesh;
    }
};
} // namespace rpc

namespace {
using namespace rpc;
using namespace rpc::overlaps;

Vector3 vector(const sol::table& t) { return {t.get<float>("x"), t.get<float>("y"), t.get<float>("z")}; }

sol::table table(sol::state_view lua, Vector3 p) { return lua.create_table_with("x", p.x, "y", p.y, "z", p.z); }

void bindScan(sol::state& lua) {
    // Replacing a method frees the old binding. These would still read their member pointer from it, all others
    // are plain functions. Lua may wrap every one of them afterwards.
    sol::usertype<Geometry> shape = lua["Geometry"];
    shape.set_function("grass", [](Geometry& g, double x, double y, double z, double seed, double size, int count,
                                   uint32_t a, uint32_t b, uint32_t c, uint32_t d) {
        g.grass(x, y, z, seed, size, count, a, b, c, d);
    });
    shape.set_function("fern", [](Geometry& g, double x, double y, double z, double seed, double height, uint32_t a,
                                  uint32_t b, uint32_t c, uint32_t d) { g.fern(x, y, z, seed, height, a, b, c, d); });
    shape.set_function("still", [](Geometry& g) { g.still(); });
    shape.set_function("upload", [](Geometry&) {});

    lua.new_usertype<Shape>("ScanShape", sol::no_constructor, "parts", &Shape::parts,
                           "count", [](const Shape& mesh) { return mesh.faces.size(); });
    auto scan = lua.create_named_table("scan");
    scan["model"] = &loadModel;
    scan["mesh"] = [](const Geometry& g, sol::table starts) {
        std::vector<std::size_t> first(starts.size());
        for (std::size_t i = 0; i < first.size(); ++i) first[i] = starts.raw_get<std::size_t>(i + 1);
        return GeometryProbe::faces(g, first);
    };
    scan["threads"] = [](unsigned count) { threads = count; };
    scan["cores"] = [] { return std::thread::hardware_concurrency(); };
    scan["directory"] = [](const std::string& path) { std::filesystem::create_directories(path); };

    lua.new_usertype<Finding>(
        "ScanFinding", sol::no_constructor, "size", sol::readonly(&Finding::size), "depth", sol::readonly(&Finding::depth),
        "seen", sol::readonly(&Finding::seen), "share", sol::readonly(&Finding::share),
        "kind", sol::property([](const Finding& f) { return std::array{"flicker", "twin", "graze", "pierce"}[int(f.kind)]; }),
        "standing", sol::readonly(&Finding::standing),
        // From the same paint to black on white. Another material always shows a little.
        "contrast", sol::property([](const Finding& f) {
            const auto &a = f.colors[0], &b = f.colors[1];
            const int steps = std::abs(a.r - b.r) + std::abs(a.g - b.g) + std::abs(a.b - b.b);
            return std::min(1.0f, float(steps) / 765 + (a.a == b.a ? 0 : 0.05f));
        }),
        "sides", [](const Finding& f) { return std::tuple(f.meshes[0], f.parts[0], f.meshes[1], f.parts[1]); },
        "point", [](const Finding& f, sol::this_state s) { return table(s, f.seen ? f.point : f.spots[0].point); },
        "eye", [](const Finding& f, sol::this_state s) { return table(s, f.eye); });
    lua.new_usertype<Scene>(
        "ScanScene", sol::constructors<Scene(double, double)>(), "size", &Scene::size,
        "add", [](Scene& scene, const Shape& mesh, double x, double y, double z, sol::optional<float> yaw,
                  sol::optional<float> scale) {
            return scene.add(mesh, {x, y, z, yaw.value_or(0), scale.value_or(1), yaw.has_value()});
        },
        "search", [](Scene& scene, float half, sol::table eyes, float reach, sol::table options) {
            Settings settings;
            settings.gap = options.get_or("gap", settings.gap);
            settings.grazing = options.get_or("grazing", settings.grazing);
            std::vector<Vector3> points;
            for (std::size_t i = 1; i <= eyes.size(); ++i) points.push_back(vector(eyes[i]));
            auto findings = scene.search(half, settings);
            scene.look(findings, points, reach);
            return sol::as_table(std::move(findings));
        },
        // Lua does not know how large a scene is and would keep dozens of them.
        "release", [](Scene& scene) { scene = Scene(0, 0); },
        "picture", [](Scene& scene, const Finding& finding, sol::table eye, sol::table point, const std::string& path,
                      int width, int height) {
            auto image = scene.picture(finding, vector(eye), vector(point), width, height);
            const bool saved = ExportImage(image, path.c_str());
            UnloadImage(image);
            return saved;
        });
}
} // namespace

int main(int argc, char** argv) {
    SetTraceLogLevel(LOG_WARNING);
    try {
        sol::state lua;
        lua.open_libraries();
        auto arguments = lua.create_named_table("arg");
        for (int i = 0; i < argc; ++i) arguments[i] = argv[i];
        lua.create_named_table("clock", "now", [] {
            return std::chrono::duration<double>(std::chrono::steady_clock::now().time_since_epoch()).count();
        });
        bindPhysics(lua);
        bindGeometry(lua);
        bindScan(lua);
        auto result = lua.safe_script_file("tests/overlaps/init.lua", sol::script_pass_on_error);
        if (result.valid()) return 0;
        const sol::error error = result;
        std::cerr << error.what() << '\n';
    } catch (const std::exception& error) {
        std::cerr << error.what() << '\n';
    }
    return 1;
}
