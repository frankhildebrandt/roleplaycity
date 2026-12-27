#include "rig.hpp"
#include "modules.hpp"

#include <external/cgltf.h>
#include <raymath.h>
#include <rlgl.h>
#include <sol/sol.hpp>

#include <algorithm>
#include <memory>
#include <stdexcept>

namespace {
class Rig {
  public:
    explicit Rig(const std::string& path) {
        cgltf_options options{};
        cgltf_data* parsed = nullptr;
        if (cgltf_parse_file(&options, path.c_str(), &parsed) != cgltf_result_success)
            throw std::runtime_error("Could not read " + path);
        data.reset(parsed);
        if (data->file_type != cgltf_file_type_glb || data->buffers_count != 1 || data->buffers[0].uri ||
            data->skins_count != 1 ||
            cgltf_load_buffers(&options, data.get(), path.c_str()) != cgltf_result_success ||
            cgltf_validate(data.get()) != cgltf_result_success)
            throw std::runtime_error("Expected a single embedded character rig in " + path);
    }

    rpc::Pose pose() const { return rpc::Pose(data->skins[0]); }

    std::unique_ptr<rpc::SkinMesh> part(const std::string& name, const sol::table& weights,
                                        const sol::table& animated) const {
        for (size_t i = 0; i < data->meshes_count; ++i) {
            const auto& mesh = data->meshes[i];
            if (!mesh.name || name != mesh.name || mesh.primitives_count != 1) continue;
            const auto& primitive = mesh.primitives[0];
            if (mesh.target_names_count != primitive.targets_count)
                throw std::runtime_error("Expected named morph targets for " + name);
            std::vector<float> targets(primitive.targets_count);
            rpc::MorphChannels channels;
            channels.fill(-1);
            for (size_t t = 0; t < mesh.target_names_count; ++t) {
                const auto* key = mesh.target_names[t];
                targets[t] = std::clamp(weights.get_or(key, 0.0f), 0.0f, 1.0f);
                for (size_t c = 0; c < channels.size(); ++c)
                    if (animated.get_or(c + 1, std::string{}) == key) channels[c] = static_cast<int>(t);
            }
            return std::make_unique<rpc::SkinMesh>(primitive, targets, data->skins[0].joints_count, channels);
        }
        throw std::runtime_error("Missing mesh " + name);
    }

  private:
    std::unique_ptr<cgltf_data, decltype(&cgltf_free)> data{nullptr, cgltf_free};
};
} // namespace

namespace rpc {
Surface::Surface(const std::string& path) : map(LoadTexture(path.c_str())) {
    if (!IsTextureValid(map)) throw std::runtime_error("Could not load texture " + path);
    GenTextureMipmaps(&map);
    SetTextureFilter(map, TEXTURE_FILTER_TRILINEAR);
}

// The exporter emits translation-only bind poses, with each parent before its children.
Pose::Pose(const cgltf_skin& skin) {
    if (skin.joints_count > matrices.size()) throw std::runtime_error("Too many joints");
    for (size_t i = 0; i < skin.joints_count; ++i) {
        const auto* node = skin.joints[i];
        if (!node->name || node->has_matrix || node->has_scale || node->has_rotation)
            throw std::runtime_error("Unsupported bind pose");
        int parent = -1;
        if (node->parent) {
            const auto* found = std::find(skin.joints, skin.joints + i, node->parent);
            if (found == skin.joints + i) throw std::runtime_error("Unordered joints");
            parent = static_cast<int>(found - skin.joints);
        }
        float world[16];
        cgltf_node_transform_world(node, world);
        joints.push_back({node->name, {world[12], world[13], world[14]}, parent, MatrixIdentity()});
    }
}

size_t Pose::index(const std::string& name) const {
    for (size_t i = 0; i < joints.size(); ++i)
        if (joints[i].name == name) return i;
    throw std::runtime_error("Unknown joint " + name);
}

static Matrix rotation(float pitch, float yaw, float roll) {
    return MatrixMultiply(MatrixMultiply(MatrixRotateZ(roll), MatrixRotateX(pitch)), MatrixRotateY(yaw));
}

void Pose::rotate(const std::string& name, float pitch, float yaw, float roll) {
    joints[index(name)].rotation = rotation(pitch, yaw, roll);
    dirty = true;
}

// Compose a second rotation in the parent frame without converting back to Euler angles.
void Pose::turn(const std::string& name, float pitch, float yaw, float roll) {
    auto& joint = joints[index(name)];
    joint.rotation = MatrixMultiply(joint.rotation, rotation(pitch, yaw, roll));
    dirty = true;
}

std::tuple<float, float, float> Pose::pivot(const std::string& name) const {
    const auto p = joints[index(name)].pivot;
    return {p.x, p.y, p.z};
}

std::tuple<float, float, float> Pose::point(const std::string& name, float x, float y, float z) {
    update();
    const auto p = Vector3Transform({x, y, z}, matrices[index(name)]);
    return {p.x, p.y, p.z};
}

void Pose::update() {
    if (!dirty) return;
    for (size_t i = 0; i < joints.size(); ++i) {
        const auto& joint = joints[i];
        const auto& p = joint.pivot;
        Matrix transform = MatrixMultiply(MatrixTranslate(-p.x, -p.y, -p.z), joint.rotation);
        transform = MatrixMultiply(transform, MatrixTranslate(p.x, p.y, p.z));
        if (joint.parent >= 0) transform = MatrixMultiply(transform, matrices[joint.parent]);
        matrices[i] = transform;
    }
    dirty = false;
}

void Pose::upload(int location) {
    update();
    rlSetUniformMatrices(location, matrices.data(), static_cast<int>(joints.size()));
}

void bindRig(sol::state& lua) {
    lua.new_usertype<Surface>("Surface", sol::constructors<Surface(const std::string&)>());
    lua.new_usertype<SkinMesh>("SkinMesh", sol::no_constructor);
    lua.new_usertype<Pose>("Pose", sol::no_constructor, "rotate", &Pose::rotate, "turn", &Pose::turn, "pivot",
                           &Pose::pivot, "point", &Pose::point);
    lua.new_usertype<Rig>("Rig", sol::constructors<Rig(const std::string&)>(), "part", &Rig::part, "pose",
                          &Rig::pose);
}
} // namespace rpc
