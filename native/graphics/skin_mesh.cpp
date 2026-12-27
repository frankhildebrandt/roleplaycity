#include "rig.hpp"

#include <external/cgltf.h>
#include <rlgl.h>

#include <algorithm>
#include <stdexcept>
#include <string_view>

namespace {
std::vector<float> unpack(const cgltf_accessor* data, size_t count, cgltf_type shape) {
    if (!data || data->count != count || data->type != shape)
        throw std::runtime_error("Invalid skin attribute");
    std::vector<float> result(count * cgltf_num_components(shape));
    if (cgltf_accessor_unpack_floats(data, result.data(), result.size()) != result.size())
        throw std::runtime_error("Unreadable skin attribute");
    return result;
}

// Morph once on selection. Subsequent frames use the GPU for skeletal deformation.
void deform(std::vector<float>& positions, std::vector<float>& normals, const cgltf_morph_target& target,
            float weight) {
    for (size_t i = 0; i < target.attributes_count; ++i) {
        const auto& attribute = target.attributes[i];
        if (attribute.type != cgltf_attribute_type_position && attribute.type != cgltf_attribute_type_normal)
            continue;
        auto& dst = attribute.type == cgltf_attribute_type_position ? positions : normals;
        const auto delta = unpack(attribute.data, dst.size() / 3, cgltf_type_vec3);
        for (size_t n = 0; n < dst.size(); ++n)
            dst[n] += weight * delta[n];
    }
}
} // namespace

rpc::SkinMesh::SkinMesh(const cgltf_primitive& part, const std::vector<float>& targets, int jointCount,
                        const MorphChannels& channels) {
    const auto* base = cgltf_find_accessor(&part, cgltf_attribute_type_position, 0);
    if (!base || base->count > 65535 || part.type != cgltf_primitive_type_triangles || !part.indices ||
        part.indices->component_type != cgltf_component_type_r_16u || part.indices->count % 3 != 0 ||
        part.indices->count > 3000000 || jointCount < 1 || jointCount > jointLimit)
        throw std::runtime_error("Unsupported skinned mesh");
    auto read = [&](cgltf_attribute_type type, cgltf_type shape) {
        return unpack(cgltf_find_accessor(&part, type, 0), base->count, shape);
    };
    auto positions = unpack(base, base->count, cgltf_type_vec3);
    auto normals = read(cgltf_attribute_type_normal, cgltf_type_vec3);
    auto uv = read(cgltf_attribute_type_texcoord, cgltf_type_vec2);
    std::vector<float> secondary;
    if (const auto* data = cgltf_find_accessor(&part, cgltf_attribute_type_texcoord, 1))
        secondary = unpack(data, base->count, cgltf_type_vec2);
    std::vector<Color> colors;
    for (size_t a = 0; a < part.attributes_count; ++a) {
        const auto& attribute = part.attributes[a];
        if (!attribute.name || std::string_view(attribute.name) != "_DETAIL") continue;
        const auto mask = unpack(attribute.data, base->count, cgltf_type_vec3);
        colors.reserve(base->count);
        for (size_t i = 0; i < mask.size(); i += 3)
            colors.push_back(ColorFromNormalized({mask[i], mask[i + 1], mask[i + 2], 1}));
        break;
    }
    auto weights = read(cgltf_attribute_type_weights, cgltf_type_vec4);
    auto joints = read(cgltf_attribute_type_joints, cgltf_type_vec4);
    if (std::any_of(joints.begin(), joints.end(), [=](float n) { return !(n >= 0 && n < jointCount); }))
        throw std::runtime_error("Invalid joint index");
    std::vector<unsigned char> bones(joints.begin(), joints.end());
    std::vector<unsigned short> indices(part.indices->count);
    if (cgltf_accessor_unpack_indices(part.indices, indices.data(), 2, indices.size()) != indices.size())
        throw std::runtime_error("Invalid triangle indices");
    for (size_t i = 0; i < targets.size(); ++i)
        if (targets[i] > 0) deform(positions, normals, part.targets[i], targets[i]);

    std::array<std::vector<float>, 2 * morphCount> deltas;
    for (size_t i = 0; i < channels.size(); ++i) {
        if (channels[i] < 0) continue;
        const auto& target = part.targets[channels[i]];
        for (size_t a = 0; a < target.attributes_count; ++a) {
            const auto& attribute = target.attributes[a];
            if (attribute.type == cgltf_attribute_type_position)
                deltas[i] = unpack(attribute.data, base->count, cgltf_type_vec3);
            if (attribute.type == cgltf_attribute_type_normal)
                deltas[i + morphCount] = unpack(attribute.data, base->count, cgltf_type_vec3);
        }
    }

    gpu.vertexCount = static_cast<int>(base->count);
    gpu.triangleCount = static_cast<int>(indices.size() / 3);
    gpu.vertices = positions.data();
    gpu.normals = normals.data();
    gpu.texcoords = uv.data();
    gpu.texcoords2 = secondary.empty() ? nullptr : secondary.data();
    gpu.colors = colors.empty() ? nullptr : &colors.front().r;
    gpu.boneIndices = bones.data();
    gpu.boneWeights = weights.data();
    // DrawMesh selects indexed rendering by the presence of the CPU index buffer.
    gpu.indices = static_cast<unsigned short*>(MemAlloc(indices.size() * sizeof(unsigned short)));
    if (!gpu.indices) throw std::bad_alloc();
    std::copy(indices.begin(), indices.end(), gpu.indices);
    UploadMesh(&gpu, false);
    gpu.vertices = gpu.normals = gpu.texcoords = gpu.texcoords2 = gpu.boneWeights = nullptr;
    gpu.boneIndices = nullptr;
    gpu.colors = nullptr;
    // The element buffer uses no vertex attribute. Slot 6 is available alongside 9 through 15.
    constexpr std::array<unsigned int, 2 * morphCount> slots{9, 10, 11, 12, 13, 14, 15, 6};
    rlEnableVertexArray(gpu.vaoId);
    for (size_t i = 0; i < buffers.size(); ++i) {
        if (deltas[i].empty()) continue;
        const auto slot = slots[i];
        buffers[i] = rlLoadVertexBuffer(deltas[i].data(), deltas[i].size() * sizeof(float), false);
        rlSetVertexAttribute(slot, 3, RL_FLOAT, false, 0, 0);
        rlEnableVertexAttribute(slot);
    }
    rlDisableVertexArray();
    rlDisableVertexBuffer();
}

rpc::SkinMesh::~SkinMesh() {
    for (auto buffer : buffers)
        if (buffer) rlUnloadVertexBuffer(buffer);
    UnloadMesh(gpu);
}
