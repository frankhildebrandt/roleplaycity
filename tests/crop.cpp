#include "graphics/cloth/pattern.hpp"
#include "graphics/cloth/workshop.hpp"
#include <fstream>
#include <chrono>
#include <iostream>
#include <map>

namespace {
using namespace rpc::cloth;
using Clock = std::chrono::steady_clock;
void check(bool valid, const std::string& message) {
    if (!valid) throw std::runtime_error(message);
}
using Point = std::array<float, 3>;
using Triangle = std::array<Point, 3>;
// Preserve winding, but allow a different first corner and independent numbering at UV boundaries.
struct Surface {
    std::map<Triangle, std::array<Index, 3>> triangles;
    std::vector<std::vector<float>> fields;
    explicit Surface(const cgltf_mesh& mesh) {
        auto& p = mesh.primitives[0];
        auto* xyz = cgltf_find_accessor(&p, cgltf_attribute_type_position, 0);
        auto points = rpc::unpack(xyz, xyz->count, cgltf_type_vec3);
        auto add = [&](const cgltf_accessor* a) { fields.push_back(rpc::unpack(a, xyz->count, a->type)); };
        for (auto kind : {cgltf_attribute_type_normal, cgltf_attribute_type_texcoord,
                          cgltf_attribute_type_joints, cgltf_attribute_type_weights})
            add(cgltf_find_accessor(&p, kind, 0));
        add(cgltf_find_accessor(&p, cgltf_attribute_type_texcoord, 1));
        for (size_t i = 0; i < p.attributes_count; ++i) {
            const auto& attribute = p.attributes[i];
            if (attribute.type != cgltf_attribute_type_custom) continue;
            check(attribute.name && std::string_view(attribute.name) == "_DETAIL",
                  "Unexpected motion channel");
            auto detail = rpc::unpack(attribute.data, xyz->count, cgltf_type_vec3);
            check(std::all_of(detail.begin(), detail.end(), [](float x) { return x == 0; }),
                  "Nonzero skin detail");
        }
        for (size_t i = 0; i < p.targets_count; ++i)
            add(p.targets[i].attributes[0].data);
        std::vector<Index> indices(p.indices->count);
        cgltf_accessor_unpack_indices(p.indices, indices.data(), 2, indices.size());
        for (size_t i = 0; i < indices.size(); i += 3) {
            Triangle triangle;
            std::array<Index, 3> ids;
            for (int j = 0; j < 3; j++) {
                ids[j] = indices[i + j];
                std::copy_n(&points[3 * ids[j]], 3, triangle[j].begin());
                if (abs(triangle[j][0]) < 1e-12) triangle[j][0] = 0;
            }
            auto offset = std::min_element(triangle.begin(), triangle.end()) - triangle.begin();
            std::rotate(triangle.begin(), triangle.begin() + offset, triangle.end());
            std::rotate(ids.begin(), ids.begin() + offset, ids.end());
            triangles.emplace(triangle, ids);
        }
    }
};
void compare(const cgltf_mesh& ref, const cgltf_mesh& actual, bool extended = false) {
    std::string name = ref.name;
    auto before = ref.primitives[0].indices->count, after = actual.primitives[0].indices->count;
    check(extended ? after > before : after == before, name + " triangle count");
    check(ref.primitives[0].attributes_count == actual.primitives[0].attributes_count, name + " attributes");
    check(ref.target_names_count == actual.target_names_count, name + " target count");
    for (size_t i = 0; i < ref.target_names_count; ++i)
        check(std::string_view(ref.target_names[i]) == actual.target_names[i], name + " morph name");
    Surface a(ref), b(actual);
    check(extended ? a.triangles.size() < b.triangles.size() : a.triangles.size() == b.triangles.size(), name + " unique faces");
    check(a.fields.size() == b.fields.size(), name + " targets");
    std::vector<float> error(a.fields.size());
    for (auto& [face, ids] : a.triangles) {
        auto found = b.triangles.find(face);
        check(found != b.triangles.end(), name + " position or winding");
        for (size_t k = 0; k < a.fields.size(); ++k) {
            int width = k == 1 || k == 4 ? 2 : k == 2 || k == 3 ? 4 : 3;
            for (int i = 0; i < 3; i++)
                for (int j = 0; j < width; j++) {
                    float diff =
                        abs(a.fields[k][width * ids[i] + j] - b.fields[k][width * found->second[i] + j]);
                    if (k == 2 && a.fields[3][width * ids[i] + j] == 0 &&
                        b.fields[3][width * found->second[i] + j] == 0)
                        continue;
                    error[k] = max(error[k], diff);
                }
        }
    }
    for (size_t i = 0; i < error.size(); ++i)
        check(error[i] <= (i == 0 || i == 1 ? 1e-6f : 0.f),
              name + " field " + std::to_string(i) + " differs by " + std::to_string(error[i]));
}
void invalidate(Pattern key) {
    Cache cache;
    auto& m = cache.part(key, "top270");
    auto n = m.primitives->indices->count;
    check(&m == &cache.part(key, "top270") && cache.builds == 1, "cache hit");
    ++key.version;
    cache.part(key, "top270");
    check(cache.builds == 2, "version");
    key.cut.drop -= 10;
    check(n != cache.part(key, "top270").primitives->indices->count && cache.builds == 3, "length");
    key.body = 2;
    cache.part(key, "top270");
    check(cache.builds == 4, "body");
    for (int i = 0; i < 9; ++i) {
        key.cut.drop += 1;
        cache.part(key, "top270");
    }
    check(cache.size() == 8, "unbounded cache");
    key.cut.drop -= 9;
    cache.part(key, "top270");
    check(cache.builds == 14, "oldest cut still resident");
}
struct TemporaryCache {
    std::filesystem::path path = std::filesystem::temp_directory_path() /
                                 ("rpc-crop-" + std::to_string(Clock::now().time_since_epoch().count()));
    TemporaryCache() { check(std::filesystem::create_directory(path), "cache directory"); }
    ~TemporaryCache() {
        std::error_code error;
        std::filesystem::remove_all(path, error);
    }
};
void persistence(Pattern key) {
    TemporaryCache folder;
    auto path = folder.path / "1-top270.mesh";
    const auto name = "top270";
    auto request = [&](size_t expected) {
        Cache cache(folder.path);
        auto result = cache.get(key, name);
        check(cache.builds == expected, "incorrect disk cache hit");
        return result;
    };
    auto original = request(1);
    compare(original->mesh, request(0)->mesh);
    ++key.version;
    request(1);
    key.cut.drop -= 10;
    auto changed = request(1);
    std::filesystem::resize_file(path, 20);
    compare(changed->mesh, request(1)->mesh);
    std::ofstream(path, std::ios::binary | std::ios::app).put('x');
    request(1);
    Cache unwritable(path);
    compare(changed->mesh, unwritable.part(key, name));
    std::shared_ptr<Job> job;
    {
        Workshop worker(folder.path);
        job = worker.request(key, name, true);
        compare(changed->mesh, job->mesh());
        check(job->ready(), "finished job");
        // The worker reports its cache just after it has delivered the last job.
        const auto deadline = Clock::now() + std::chrono::seconds(10);
        auto [running, waiting, pieces, bytes] = worker.load();
        while ((running || waiting) && Clock::now() < deadline) {
            std::this_thread::yield();
            std::tie(running, waiting, pieces, bytes) = worker.load();
        }
        check(!running && !waiting && pieces > 0 && bytes > 0, "workload of an idle workshop");
    }
    compare(changed->mesh, job->mesh());
}

void bench(const Pattern& key) {
    std::vector<std::string> names{"top" + std::to_string(key.id), "topTrim" + std::to_string(key.id)};
    if (key.id == 278) names.push_back("topCups278");
    std::vector<double> cold, warm, writes, reads;
    size_t bytes = 0;
    for (int i = 0; i < 9; i++) {
        Cache cache;
        auto measure = [&](int repeats) {
            auto start = Clock::now();
            for (int j = 0; j < repeats; j++)
                for (auto& name : names)
                    cache.part(key, name);
            return std::chrono::duration<double, std::micro>(Clock::now() - start).count() / repeats;
        };
        cold.push_back(measure(1));
        warm.push_back(measure(1000));
        bytes = cache.bytes();
        check(cache.builds == 1, "redraft");
        TemporaryCache folder;
        auto timed = [&](bool hit) {
            Cache worker(folder.path);
            worker.warm();
            auto start = Clock::now();
            for (auto& name : names)
                worker.get(key, name);
            auto elapsed = std::chrono::duration<double, std::micro>(Clock::now() - start).count();
            check(worker.builds == (hit ? 0 : 1), "disk benchmark miss");
            return elapsed;
        };
        writes.push_back(timed(false));
        reads.push_back(timed(true));
    }
    std::sort(writes.begin(), writes.end());
    std::sort(reads.begin(), reads.end());
    std::sort(cold.begin(), cold.end());
    std::sort(warm.begin(), warm.end());
    std::cout << key.body << " " << key.id << " " << cold[4] << " " << warm[4] << " " << bytes << " "
              << writes[4] << " " << reads[4] << std::endl;
}
} // namespace
int main(int argc, char** argv) {
    sol::state lua;
    lua.open_libraries(sol::lib::base, sol::lib::table);
    sol::table patterns = lua.script_file("games/linden/character/corvane/patterns.lua");
    invalidate(readPattern(patterns[270], 1));
    if (argc == 1) persistence(readPattern(patterns[270], 1));
    for (int body : {1, 2}) {
        Cache cache;
        size_t checked = 0;
        for (int id = 270; id < 280; id++) {
            auto key = readPattern(patterns[id], body);
            if (argc == 2 && std::string_view(argv[1]) == "bench") {
                bench(key);
                continue;
            }
            auto lib = rpc::loadGlb("assets/characters/corvane-crops-" + std::to_string(1 + (id - 270) / 2) +
                                    (body == 1 ? "-male.glb" : "-female.glb"));
            for (size_t i = 0; i < lib->meshes_count; i++) {
                auto& mesh = lib->meshes[i];
                if (std::string_view(mesh.name).find(std::to_string(id)) != std::string_view::npos) {
                    const bool extended = body == 2 && std::string_view(mesh.name).starts_with("topTrim278");
                    compare(mesh, cache.part(key, mesh.name), extended);
                    ++checked;
                }
            }
        }
        if (argc == 1) check(checked == 66, "incomplete crop library");
    }
}
