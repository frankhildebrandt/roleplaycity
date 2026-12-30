#include "rig.hpp"
#include "figure_shape.hpp"
#include "glb.hpp"
#include "head_field.hpp"
#include "gpu/mesh_image.hpp"
#include "modules.hpp"
#include "shirt_fit.hpp"
#include "tattoos.hpp"
#include "ink_mesh.hpp"
#include "ink_canvas.hpp"
#include "ink_loader.hpp"
#include "torso_shape.hpp"

#include <raymath.h>
#ifndef RPC_GPU
#include <rlgl.h>
#endif
#include <sol/sol.hpp>

#include <algorithm>
#include <memory>
#include <stdexcept>
#include <string_view>
#include <utility>

namespace {
class Rig {
  public:
    explicit Rig(const std::string& path) : data(rpc::loadGlb(path)) {
        if (data->skins_count != 1)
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
            channels.targets.fill(-1);
            for (size_t t = 0; t < mesh.target_names_count; ++t) {
                const std::string key = mesh.target_names[t];
                if (key.starts_with("blink:")) {
                    const float weight = std::clamp(weights.get_or(key.substr(6), 0.0f), 0.0f, 1.0f);
                    if (weight > 0) channels.closing.emplace_back(t, weight);
                    continue;
                }
                targets[t] = std::clamp(weights.get_or(key, 0.0f), 0.0f, 1.0f);
                for (size_t c = 0; c < channels.targets.size(); ++c)
                    if (animated.get_or(c + 1, std::string{}) == key) channels.targets[c] = static_cast<int>(t);
            }
            const rpc::TorsoShape shape{weights.get_or("body", 0), weights.get_or("chest", 0.0f),
                                        weights.get_or("bust", 0.0f), weights.get_or("neckline", 0.0f),
                                        weights.get_or("bustL", 0.0f), weights.get_or("bustR", 0.0f),
                                        weights.get_or("liftL", 0.0f), weights.get_or("liftR", 0.0f),
                                        weights.get_or("cleavage", 0.0f), weights.get_or("opening", 0.0f),
                                        weights.get_or("gather", 0.0f), weights.get_or("sculpted", 0.0f)};
            const rpc::FigureShape figure{
                weights.get_or("fullness", 0.0f), weights.get_or("belly", 0.0f), weights.get_or("hipWidth", 0.0f),
                weights.get_or("glutes", 0.0f), weights.get_or("thighSize", 0.0f), weights.get_or("armSize", 0.0f),
                weights.get_or("thighGap", 0.0f), weights.get_or("calfSize", 0.0f)};
            const sol::optional<rpc::SkinMesh*> inside = weights["jacketInside"];
            rpc::ShirtFit fit{weights.get_or("outerSleeve", 0.0f), name.starts_with("dress"),
                                    name.starts_with("upper") || name.starts_with("top"),
                                    name.starts_with("openCoat") || name.starts_with("jacket"),
                                    name.starts_with("bra") || name.starts_with("swimTop"),
                                    inside && *inside ? (*inside)->front() : nullptr,
                                    weights.get_or("jacketAllowance", 0.0f), name.starts_with("armwear"),
                                    weights.get_or("overWaist", false), weights.get_or("snugWaist", false)};
            const sol::optional<rpc::HeadField*> head = weights["headField"];
            if (head) fit.head = *head;
            const int pick = weights.get_or("picking", false) ? rpc::tattoos::partIndex(name) : -1;
            return std::make_unique<rpc::SkinMesh>(mesh, std::move(targets), data->skins[0].joints_count,
                                                   channels, shape, fit, figure, pick);
        }
        throw std::runtime_error("Missing mesh " + name);
    }

    // Sum the given facial targets of the skin into a movement for everything worn on this head.
    std::unique_ptr<rpc::HeadField> field(const sol::table& weights) const {
        const cgltf_mesh *begin = data->meshes, *end = begin + data->meshes_count;
        const auto* mesh = std::find_if(begin, end, [](const cgltf_mesh& m) {
            return m.name && std::string_view(m.name) == "skin";
        });
        if (mesh == end) throw std::runtime_error("Missing skin");
        const auto& part = mesh->primitives[0];
        const auto* base = cgltf_find_accessor(&part, cgltf_attribute_type_position, 0);
        const auto points = rpc::unpack(base, base->count, cgltf_type_vec3);
        std::vector<float> moves(points.size());
        std::size_t found = 0;
        for (std::size_t t = 0; t < mesh->target_names_count; ++t) {
            const sol::optional<float> weight = weights[mesh->target_names[t]];
            if (!weight) continue;
            ++found;
            const auto delta = rpc::unpack(part.targets[t].attributes[0].data, base->count, cgltf_type_vec3);
            for (std::size_t i = 0; i < moves.size(); ++i) moves[i] += *weight * delta[i];
        }
        std::size_t asked = 0;
        weights.for_each([&asked](const sol::object&, const sol::object&) { ++asked; });
        if (found != asked) throw std::runtime_error("Unknown facial target");
        return std::make_unique<rpc::HeadField>(points, moves);
    }

  private:
    rpc::Glb data;
};
} // namespace

namespace rpc {
Surface::Surface(const std::string& path) : Surface(path, 0, "") {}

// The illustrated torso samples only ink on an opaque white canvas. A blank one needs one texel.
Surface::Surface(int body, const std::string& ink) {
    const int side = ink.empty() ? 1 : 1024;
    MeshImage mask(GenImageColor(side, side, WHITE));
    if (!IsImageValid(mask.image)) throw std::runtime_error("Could not allocate tattoo canvas");
    upload(mask.image, body, ink);
}

Surface::Surface(const std::string& path, int body, const std::string& code) {
    MeshImage pixels(LoadImage(path.c_str()));
    if (!IsImageValid(pixels.image)) throw std::runtime_error("Could not load texture " + path);
    upload(pixels.image, body, code);
}

// Only an empty path selects the illustrated torso. Never use a skin texture for that part.
Surface::Surface(const std::string& path, int body, const std::string& code, const InkCanvas& layers,
                 const InkCanvas& draft) {
    MeshImage pixels(path.empty() ? GenImageColor(InkCanvas::side, InkCanvas::side, WHITE)
                                  : LoadImage(path.c_str()));
    if (!IsImageValid(pixels.image)) throw std::runtime_error("Could not load tattoo surface");
    if (!code.empty()) applyTattoos(pixels.image, body, code);
    layers.compose(pixels.image, &draft);
    upload(pixels.image, body, "");
}

// The blank tattoo mask is a single white texel with no smaller mip level.
void Surface::upload(Image image, int body, const std::string& code) {
    if (!code.empty()) applyTattoos(image, body, code);
#ifdef RPC_GPU
    *map = gpu::MeshTexture(gpu::uploadTexture(image, false));
#else
    auto& texture = map->texture;
    texture = LoadTextureFromImage(image);
    if (!IsTextureValid(texture)) throw std::runtime_error("Could not upload character texture");
    if (texture.width == 1 && texture.height == 1) return;
    GenTextureMipmaps(&texture);
    SetTextureFilter(texture, TEXTURE_FILTER_TRILINEAR);
#endif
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

// Read the displayed local orientation, including an interrupted blend.
std::tuple<float, float, float, float> Pose::orientation(const std::string& name) const {
    const auto& joint = joints[index(name)];
    const auto q = joint.overlay ? *joint.overlay : QuaternionFromMatrix(joint.rotation);
    return {q.x, q.y, q.z, q.w};
}

// Keep the base rotation intact even when the animation leaves a joint untouched.
void Pose::blend(const std::string& name, float x, float y, float z, float w, float weight) {
    auto& joint = joints[index(name)];
    if (weight <= 0) {
        joint.overlay.reset();
    } else {
        const auto target = QuaternionNormalize({x, y, z, w});
        joint.overlay =
            weight >= 1 ? target : QuaternionSlerp(QuaternionFromMatrix(joint.rotation), target, weight);
    }
    dirty = true;
}

std::tuple<float, float, float> Pose::pivot(const std::string& name) const {
    const auto p = joints[index(name)].pivot;
    return {p.x, p.y, p.z};
}

std::tuple<float, float, float> Pose::point(const std::string& name, float x, float y, float z) {
    const auto p = Vector3Transform({x, y, z}, matrix(name));
    return {p.x, p.y, p.z};
}

Matrix Pose::matrix(const std::string& name) {
    update();
    return matrices[index(name)];
}

void Pose::update() {
    if (!dirty) return;
    for (size_t i = 0; i < joints.size(); ++i) {
        const auto& joint = joints[i];
        const auto& p = joint.pivot;
        Matrix transform = joint.overlay ? QuaternionToMatrix(*joint.overlay) : joint.rotation;
        // Rotating around p only adds a translation by p - R*p.
        const auto offset = Vector3Subtract(p, Vector3Transform(p, transform));
        transform.m12 = offset.x;
        transform.m13 = offset.y;
        transform.m14 = offset.z;
        if (joint.parent >= 0) transform = MatrixMultiply(transform, matrices[joint.parent]);
        matrices[i] = transform;
#ifdef RPC_GPU
        columns[i] = MatrixToFloatV(transform);
#endif
    }
    dirty = false;
}

#ifdef RPC_GPU
const std::array<float16, jointLimit>& Pose::palette() {
    update();
    return columns;
}
#else
void Pose::upload(int location) {
    update();
    rlSetUniformMatrices(location, matrices.data(), static_cast<int>(joints.size()));
}
#endif

void bindRig(sol::state& lua) {
    lua.new_usertype<InkLoader>("InkLoader", sol::constructors<InkLoader()>(), "append", &InkLoader::append,
                                "take", &InkLoader::take, "cancel", &InkLoader::cancel);
    lua.new_usertype<InkCanvas>("InkCanvas", sol::constructors<InkCanvas()>(), "append", &InkCanvas::append,
                                "touches", &InkCanvas::touches);
    lua.new_usertype<Surface>("Surface",
                              sol::constructors<Surface(const std::string&), Surface(int, const std::string&),
                                                Surface(const std::string&, int, const std::string&),
                                                Surface(const std::string&, int, const std::string&,
                                                        const InkCanvas&, const InkCanvas&)>(),
                              "patterns", &Surface::patterns);
    lua.new_usertype<SkinMesh>("SkinMesh", sol::no_constructor, "pick", &SkinMesh::pick);
    lua.new_usertype<Pose>("Pose", sol::no_constructor, "rotate", &Pose::rotate, "turn", &Pose::turn, "pivot",
                           &Pose::pivot, "point", &Pose::point, "orientation", &Pose::orientation, "blend",
                           &Pose::blend);
    lua.new_usertype<HeadField>("HeadField", sol::no_constructor, "at",
                                [](const HeadField& field, float x, float y, float z) {
                                    const auto move = field.at({x, y, z});
                                    return std::make_tuple(move.x, move.y, move.z);
                                });
    lua.new_usertype<Rig>("Rig", sol::constructors<Rig(const std::string&)>(), "part", &Rig::part, "pose",
                          &Rig::pose, "field", &Rig::field);
}
} // namespace rpc
