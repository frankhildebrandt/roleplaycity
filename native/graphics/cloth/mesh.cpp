#include "mesh.hpp"
namespace rpc::cloth {
namespace {
void push(std::vector<float>& out, Vec v) {
    out.push_back(v.x);
    out.push_back(v.y);
    out.push_back(v.z);
}
float quantize(double x) {
    return std::nearbyint(float(x) * 32767.f) / 32767.f;
}
float uv(double x) {
    return std::nearbyint(float(x) * 65535.f) / 65535.f;
}
} // namespace
void Mesh::vertex(const Vertex& v, Corner corner, int role, const Block& block, bool skin) {
    auto p = skin ? v.point : v.outer;
    push(streams[0], p);
    push(streams[1], skin ? v.normal.unit() : v.smooth);
    streams[2].push_back(skin ? uv(corner.u) : .13 * atan2(p.x, -p.z - .035));
    streams[2].push_back(skin ? uv(corner.v) : -p.y);
    std::array<int, 4> ids{};
    std::array<double, 4> weights{};
    for (size_t i = 0; i < v.weights.size(); ++i) {
        double w = v.weights[i];
        int id = block.bones[i];
        if (w <= weights.back()) continue;
        for (int j = 0; j < 4; j++)
            if (w > weights[j] || (w == weights[j] && id < ids[j])) {
                std::swap(w, weights[j]);
                std::swap(id, ids[j]);
            }
    }
    double sum = weights[0] + weights[1] + weights[2] + weights[3];
    if (!(sum > 0)) throw std::runtime_error("Unweighted cloth vertex");
    int left = 65535;
    for (int j = 3; j >= 0; --j) {
        int steps = j ? int(std::nearbyint(float(weights[j] / sum) * 65535.f)) : left;
        left -= steps;
        weights[j] = steps / 65535.;
    }
    for (int j = 0; j < 4; j++) {
        streams[3].push_back(ids[j]);
        streams[4].push_back(weights[j]);
    }
    streams[5].push_back(skin ? 0 : role);
    streams[5].push_back(0);
    if (skin) push(streams[6], {});
    for (size_t i = 0; i < block.morphs + skin; ++i) {
        auto d = skin && i == 4 ? v.ease : v.morph[i - (skin && i > 4)];
        push(streams[7 + i], d);
    }
}
Mesh::Mesh(const Panels& p, const Block& block, const std::string& label, bool skin) : name(label) {
    struct Seam {
        int prev, role;
        Corner corner;
    };
    std::vector<int> first(p.vertices.size(), -1);
    std::vector<Seam> seams;
    for (auto& face : p.faces) {
        if (skin ? face.role != Skin : face.role < 0) continue;
        for (auto c : face.c) {
            auto& start = first[c.id];
            int id = start;
            for (; id >= 0; id = seams[id].prev) {
                auto& s = seams[id];
                if (skin ? s.corner.u == c.u && s.corner.v == c.v : s.role == face.role) break;
            }
            if (id < 0) {
                if (seams.size() >= 65535) throw std::runtime_error("Too many cloth corners");
                vertex(p.vertices[c.id], c, face.role, block, skin);
                id = int(seams.size());
                seams.push_back({start, face.role, c});
                start = id;
            }
            indices.push_back(id);
        }
    }
    // Match the baked skin, which omits morphs that never touch this cut.
    for (size_t i = 7; i < streams.size(); ++i) {
        auto& stream = streams[i];
        if (std::none_of(stream.begin(), stream.end(), [](float x) { return abs(x) > 1e-7; }))
            stream.clear();
        else
            std::transform(stream.begin(), stream.end(), stream.begin(), quantize);
    }
    bind(skin);
}
void Mesh::bind(bool skin) {
    mesh.name = name.data();
    mesh.primitives = &primitive;
    mesh.primitives_count = 1;
    mesh.target_names = labels.data();
    if (!skin) std::rotate(names.begin() + 4, names.begin() + 5, names.end());
    size_t count = 0;
    primitive.type = cgltf_primitive_type_triangles;
    primitive.attributes = attributes.data();
    primitive.attributes_count = skin ? 7 : 6;
    primitive.targets = targets.data();
    constexpr cgltf_attribute_type kinds[] = {cgltf_attribute_type_position, cgltf_attribute_type_normal,
                                              cgltf_attribute_type_texcoord, cgltf_attribute_type_joints,
                                              cgltf_attribute_type_weights,  cgltf_attribute_type_texcoord,
                                              cgltf_attribute_type_custom};
    for (size_t i = 0; i < streams.size(); ++i) {
        if (streams[i].empty()) continue;
        auto& a = accessors[i];
        auto& attr = attributes[i];
        views[i].data = streams[i].data();
        views[i].size = streams[i].size() * sizeof(float);
        a.buffer_view = &views[i];
        a.component_type = cgltf_component_type_r_32f;
        a.type = i == 2 || i == 5 ? cgltf_type_vec2 : i == 3 || i == 4 ? cgltf_type_vec4 : cgltf_type_vec3;
        a.count = streams[0].size() / 3;
        a.stride = cgltf_num_components(a.type) * sizeof(float);
        attr.data = &a;
        attr.type = i < 7 ? kinds[i] : cgltf_attribute_type_position;
        if (i == 5) attr.index = 1;
        if (i == 6) attr.name = detail.data();
        if (i >= 7) {
            labels[count] = names[i - 7].data();
            targets[count].attributes = &attr;
            targets[count++].attributes_count = 1;
        }
    }
    mesh.target_names_count = primitive.targets_count = count;
    auto& a = accessors.back();
    primitive.indices = &a;
    views.back().data = indices.data();
    views.back().size = indices.size() * sizeof(Index);
    a.buffer_view = &views.back();
    a.count = indices.size();
    a.stride = sizeof(Index);
    a.type = cgltf_type_scalar;
    a.component_type = cgltf_component_type_r_16u;
}
size_t Mesh::bytes() const {
    size_t n = sizeof(*this) + indices.capacity() * sizeof(Index);
    for (auto& s : streams)
        n += s.capacity() * sizeof(float);
    return n;
}
} // namespace rpc::cloth
