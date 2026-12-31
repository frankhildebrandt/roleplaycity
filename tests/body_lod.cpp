#include "graphics/outfit_lod.hpp"
#include "graphics/lod_fade.hpp"
#include "graphics/glb.hpp"
#include <algorithm>
#include <cstring>
#include <iostream>
#include <map>
#include <set>

namespace {
using Index = unsigned short;
using Edge = std::pair<Index, Index>;

// Exercise the normal mapping and the buffered fallback with the same small embedded rig.
void rigFiles() {
    const std::string path = "assets/characters/corvane-waist-female.glb";
    auto mapped = rpc::loadRig(path);
    cgltf_file_options unavailable{};
    unavailable.read = [](const cgltf_memory_options*, const cgltf_file_options*, const char*, cgltf_size*,
                          void**) { return cgltf_result_io_error; };
    auto buffered = rpc::loadGlb(path, unavailable);
    if (!mapped->file.read || buffered->file.read || mapped->file_size != buffered->file_size ||
        mapped->buffers[0].data != mapped->bin ||
        std::memcmp(mapped->file_data, buffered->file_data, mapped->file_size))
        throw std::runtime_error("Mismatched rig buffers");
}

// Check index-space boundaries including UV splits, and reject newly non-manifold edges.
auto border(const std::vector<Index>& indices, size_t count) {
    std::map<Edge, int> uses;
    std::set<Edge> directed;
    if (indices.empty() || indices.size() % 3) throw std::runtime_error("Incomplete triangles");
    for (size_t i = 0; i < indices.size(); i += 3) {
        for (size_t j = 0; j < 3; ++j) {
            Index a = indices[i + j], b = indices[i + (j + 1) % 3];
            if (a == b || a >= count || !directed.emplace(a, b).second)
                throw std::runtime_error("Invalid triangle edge");
            ++uses[std::minmax(a, b)];
        }
    }
    std::erase_if(directed, [&](Edge e) { return uses.at(std::minmax(e.first, e.second)) == 2; });
    return directed;
}
// Two material panels, a change in dominant joint and a pinned hem on one continuous grid.
void outfit() {
    constexpr int width = 30;
    std::vector<float> xyz, n, roles, drape, joints, weights;
    std::vector<Index> full;
    std::set<Index> anchors;
    for (int y = 0; y < width; ++y)
        for (int x = 0; x < width; ++x) {
            auto i = static_cast<Index>(y * width + x);
            xyz.insert(xyz.end(), {x * 0.012f, y * 0.012f, 0});
            n.insert(n.end(), {0, 0, 1});
            roles.insert(roles.end(), {x < 10 ? 0.f : 1.f, 0});
            drape.insert(drape.end(), {0, y < 4 ? 0.f : 0.25f, 0});
            joints.insert(joints.end(), {y < 20 ? 1.f : 2.f, 0, 0, 0});
            weights.insert(weights.end(), {1, 0, 0, 0});
            if (x == 9 || x == 10 || y == 3 || y == 4 || y == 19 || y == 20) anchors.insert(i);
            if (!x || !y) continue;
            for (int v : {i - width - 1, i - width, int(i), i - width - 1, int(i), i - 1})
                full.push_back(v);
        }
    auto reduced = rpc::outfitLod(xyz, n, full, roles, drape, joints, weights).get();
    if (reduced.size() >= full.size() || border(full, width * width) != border(reduced, width * width))
        throw std::runtime_error("Outfit border changed");
    for (auto i : reduced)
        anchors.erase(i);
    if (!anchors.empty()) throw std::runtime_error("Outfit anchor lost");
}
void transitions() {
    using rpc::LodFade;
    if (LodFade(5).lashes != 0 || LodFade(6.5f).lashes != 0.5f || LodFade(8).lashes != 1 ||
        LodFade(7).tufts != 0.5f || LodFade(27).tips != 0.5f || LodFade(28.5f).backing != 0.5f ||
        LodFade(27.5f).head != 0.5f || LodFade(30).skin != 0.5f || LodFade(32.5f).clothes != 0.5f)
        throw std::runtime_error("Unexpected transition distance");
    if (LodFade(14, 1).teeth != 0.5f || LodFade(17, 1).tips != 0.5f ||
        LodFade(15, 1).compactShadow || !LodFade(20, 1).compactShadow ||
        LodFade(26, 1).hair != 1 || LodFade(26, 1, true).hair != 0 ||
        LodFade(26, 1, true).compactShadow || LodFade(26, 1, true).teeth != 0)
        throw std::runtime_error("Unexpected distant character settings");
    for (int i = 0; i <= 4000; ++i) {
        const float distance = i * 0.01f;
        int heads = 0, skins = 0, clothes = 0;
        for (unsigned actor = 0; actor <= 256; ++actor) {
            LodFade fade(distance, actor);
            auto active = [](float x) { return x > 0 && x < 1; };
            if (active(fade.head) + active(fade.skin) + active(fade.clothes) > 1 ||
                (fade.clothes > 0 && fade.backing < 1))
                throw std::runtime_error("Overlapping mesh transitions");
            if (!actor) continue;
            if (actor <= 80) {
                heads += active(fade.head);
                skins += active(fade.skin);
                clothes += active(fade.clothes);
            }
            LodFade previous(distance - 0.01f, actor);
            for (auto part : {&LodFade::head, &LodFade::skin, &LodFade::clothes, &LodFade::backing,
                              &LodFade::tips, &LodFade::teeth, &LodFade::hair}) {
                float change = fade.*part - previous.*part;
                if (change < 0 || change > 0.011f) throw std::runtime_error("Discontinuous LOD");
            }
        }
        if (heads > 28 || skins > 50 || clothes > 36)
            throw std::runtime_error("Synchronized crowd transitions");
    }
}
} // namespace

int main() {
    rigFiles();
    transitions();
    outfit();
    for (auto body : {"male", "female"}) {
        auto glb = rpc::loadRig(std::string("assets/characters/") + body + ".glb");
        for (std::string name : {"skin", "skinHead", "skinHands"}) {
            auto end = glb->meshes + glb->meshes_count;
            auto mesh = std::find_if(glb->meshes, end, [&](auto& m) { return m.name && m.name == name; });
            if (mesh == end) throw std::runtime_error("Missing skin");
            auto& p = mesh->primitives[0];
            auto xyz = cgltf_find_accessor(&p, cgltf_attribute_type_position, 0);
            auto normals = cgltf_find_accessor(&p, cgltf_attribute_type_normal, 0);
            std::vector<Index> full(p.indices->count);
            cgltf_accessor_unpack_indices(p.indices, full.data(), sizeof(Index), full.size());
            auto seams = border(full, xyz->count);
            auto reduced = rpc::bodyLod(rpc::unpack(xyz, xyz->count, cgltf_type_vec3),
                                        rpc::unpack(normals, xyz->count, cgltf_type_vec3), full);
            std::cout << body << " " << name << " " << full.size() / 3 << " -> " << reduced.size() / 3
                      << " triangles, " << seams.size() << " border edges" << std::endl;
            if (reduced.size() >= full.size() || border(reduced, xyz->count) != seams)
                throw std::runtime_error("Unexpected body topology");
        }
    }
}
