#include "ink_mesh.hpp"
#include "glb.hpp"

#include <raymath.h>
#include <algorithm>
#include <cmath>
#include <map>

namespace rpc::tattoos {
namespace {
constexpr std::array<std::string_view, surfaces> names{
    "skin", "torso17", "arms", "waist5", "legs5", "feet", "inkLining"};

const cgltf_primitive& find(const Glb& data, std::string_view name) {
    for (size_t i = 0; i < data->meshes_count; ++i) {
        const auto& mesh = data->meshes[i];
        if (mesh.name && name == mesh.name && mesh.primitives_count == 1) return mesh.primitives[0];
    }
    throw std::runtime_error("Missing tattoo surface");
}

float cross(Vector2 a, Vector2 b) {
    return a.x * b.y - a.y * b.x;
}

Vector3 joint(const Glb& data, std::string_view name) {
    for (size_t i = 0; i < data->nodes_count; ++i) {
        const auto& node = data->nodes[i];
        if (!node.name || name != node.name) continue;
        float world[16];
        cgltf_node_transform_world(&node, world);
        return {world[12], world[13], world[14]};
    }
    throw std::runtime_error("Missing tattoo bind joint " + std::string(name));
}
} // namespace

int partIndex(std::string_view name) {
    return int(std::find(names.begin(), names.end(), name) - names.begin());
}

// Preserve the six original face ranges. The lining can only extend the journal at the end.
// Weld positions only for traversal, retaining both UV addresses at every seam.
Map::Map(int body) {
    const std::string file = body == 1 ? "male.glb" : "female.glb";
    const std::string root = "assets/characters/";
    std::map<std::array<int, 3>, int> welds;
    auto data = loadGlb(root + file);
    for (int part = 0; part < int(names.size()); ++part) {
        if (part == 1 || part == 6) data = loadGlb(root + "underwear-" + file);
        if (part == 1) {
            for (int i = 0; i < 2; ++i) {
                const std::string side = i == 0 ? "_l" : "_r";
                arms[i] = {joint(data, "upperarm" + side), joint(data, "lowerarm" + side),
                           joint(data, "hand" + side)};
                legs[i] = {joint(data, "thigh" + side), joint(data, "calf" + side),
                           joint(data, "foot" + side)};
            }
            pelvis = joint(data, "pelvis");
        }
        if (part == 5) data = loadGlb(root + "layers-" + file);
        starts[part] = int(faces.size());
        const auto& primitive = find(data, names[part]);
        const int base = int(points.size());
        const auto* vertices = cgltf_find_accessor(&primitive, cgltf_attribute_type_position, 0);
        const auto xyz = unpack(vertices, vertices->count, cgltf_type_vec3);
        const auto uv = unpack(cgltf_find_accessor(&primitive, cgltf_attribute_type_texcoord, 0),
                               vertices->count, cgltf_type_vec2);
        const auto normals = unpack(cgltf_find_accessor(&primitive, cgltf_attribute_type_normal, 0),
                                    vertices->count, cgltf_type_vec3);
        for (size_t i = 0; i < vertices->count; ++i) {
            Vector3 p{xyz[3 * i], xyz[3 * i + 1], xyz[3 * i + 2]};
            std::array key{int(std::round(p.x * 1e5f)), int(std::round(p.y * 1e5f)),
                           int(std::round(p.z * 1e5f))};
            auto [entry, added] = welds.emplace(key, int(welds.size()));
            if (added) adjacent.emplace_back();
            points.push_back({p,
                              {normals[3 * i], normals[3 * i + 1], normals[3 * i + 2]},
                              {uv[2 * i], uv[2 * i + 1]},
                              entry->second});
        }
        for (size_t i = 0; i < primitive.indices->count; i += 3) {
            Face face{};
            for (int j = 0; j < 3; ++j) {
                const int index = base + int(cgltf_accessor_read_index(primitive.indices, i + j));
                face.corners[j] = index;
                adjacent[points.at(index).weld].push_back(int(faces.size()));
            }
            faces.push_back(face);
        }
    }
    starts.back() = int(faces.size());
    if (starts[6] != (body == 1 ? 51366 : 51854) || starts.back() != triangleCount(body))
        throw std::runtime_error("Tattoo topology changed");
}

const Map& surface(int body) {
    if (body == 1) {
        static const Map male(1);
        return male;
    }
    static const Map female(2);
    return female;
}

// A tailored cut can span several charts. Lips, hands and ears retain their original head chart.
std::tuple<int, int, int> Map::anchor(int part, Vector2 uv) const {
    const int first = part == surfaces ? starts[1] : starts[part];
    const int end = part == surfaces ? starts.back() : starts[part + 1];
    for (int index = first; index < end; ++index) {
        const auto [i, j, k] = faces[index].corners;
        const auto a = points[i].uv, b = points[j].uv - a, c = points[k].uv - a;
        const float det = cross(b, c);
        if (std::abs(det) < 1e-12f) continue;
        const float u = cross(uv - a, c) / det, v = cross(b, uv - a) / det;
        if (u < -0.0001f || v < -0.0001f || u + v > 1.0001f) continue;
        const int x = std::clamp(int(std::round(4095 * u)), 0, 4095);
        return {index, x, std::clamp(int(std::round(4095 * v)), 0, 4095 - x)};
    }
    return {-1, 0, 0};
}
} // namespace rpc::tattoos
