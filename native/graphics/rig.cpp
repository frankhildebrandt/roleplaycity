#include "rig.hpp"
#include "skin_photos.hpp"
#include "cloth/pattern.hpp"
#include "cloth/workshop.hpp"
#include "body_hair.hpp"
#include "figure_shape.hpp"
#include "fit_job.hpp"
#include "body_shape.hpp"
#include "clipping.hpp"
#include "girth.hpp"
#include "glb.hpp"
#include "head_field.hpp"
#include "gpu/mesh_image.hpp"
#include "modules.hpp"
#include "shirt_fit.hpp"
#include "strap_bed.hpp"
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
#include <map>
#include <memory>
#include <stdexcept>
#include <string_view>
#include <unordered_map>
#include <utility>

namespace {
rpc::SkinPhotos photos;
std::vector<Vector2> readLine(const sol::table& values) {
    std::vector<Vector2> line;
    for (std::size_t i = 1; i < values.size(); i += 2)
        line.push_back({values.get<float>(i), values.get<float>(i + 1)});
    return line;
}

// Read the places prepared by games/linden/character/appliques.lua. All lengths are in metres.
rpc::Appliques readAppliques(const sol::optional<sol::table>& places) {
    rpc::Appliques result;
    for (std::size_t i = 1; places && i <= places->size(); ++i) {
        const sol::table place = (*places)[i];
        const auto number = [&](const char* key) { return place.get_or(key, 0.0f); };
        auto& target = result.emplace_back(rpc::AppliquePlace{
            place.get_or("back", false), place.get_or("edge", false),
            {number("x"), number("y")}, {number("left"), number("bottom"), number("width"), number("height")}, {}});
        const sol::table patches = place["patches"];
        for (std::size_t p = 1; p <= patches.size(); ++p) {
            const sol::table patch = patches[p];
            target.patches.push_back({patch.get<int>("role"), patch.get<float>("lift"), readLine(patch["left"]),
                                      readLine(patch["right"])});
            if (target.patches.back().left.size() < 2 || target.patches.back().left.size() != target.patches.back().right.size())
                throw std::invalid_argument("An applique patch needs two edges of equal length");
        }
    }
    return result;
}

// The value in a table that keeps its owner alive, or nothing.
template <class T> std::shared_ptr<T> shared(const sol::table& values, const char* key) {
    return values.get<sol::optional<std::shared_ptr<T>>>(key).value_or(nullptr);
}

using Mesh = std::shared_ptr<rpc::SkinMesh>;
using MeshJob = rpc::FitJob<rpc::SkinMesh>;

Mesh finished(Mesh mesh) {
    mesh->finish();
    return mesh;
}

// Reading the weights takes Lua, the fitting itself does not. Parts therefore come as work that any thread can do.
class Rig : public std::enable_shared_from_this<Rig> {
  public:
    explicit Rig(const std::string& path) : data(rpc::loadRig(path)) {
        if (data->skins_count != 1)
            throw std::runtime_error("Expected a single embedded character rig in " + path);
    }

    bool has(const std::string& name) const {
        return std::any_of(data->meshes, data->meshes + data->meshes_count,
                           [&](const cgltf_mesh& mesh) { return mesh.name && name == mesh.name; });
    }

    rpc::Pose pose() const { return rpc::Pose(data->skins[0]); }

    Mesh part(const std::string& name, const sol::table& weights, const sol::table& animated) const {
        return finished(cut(named(name), name, weights, animated)());
    }

    // Fit the part beside the frames.
    MeshJob start(const std::string& name, const sol::table& weights, const sol::table& animated) const {
        return MeshJob(cut(named(name), name, weights, animated));
    }

    // One lining layer. It only keeps the silhouette.
    MeshJob::Work layer(const std::string& name, const sol::table& weights, const sol::table& animated) const {
        return cut(named(name), name, weights, animated, true);
    }

    // The positions of a part before any morph.
    std::vector<float> base(const std::string& name) const {
        const auto mesh = named(name);
        const auto* positions = cgltf_find_accessor(&mesh->primitives[0], cgltf_attribute_type_position, 0);
        return rpc::unpack(positions, positions->count, cgltf_type_vec3);
    }

    Mesh sew(const std::string& name, const sol::table& weights, const sol::table& animated,
             std::shared_ptr<rpc::cloth::Job> job) const {
        return finished(cut(sewn(name, std::move(job)), name, weights, animated)());
    }

    MeshJob startSewing(const std::string& name, const sol::table& weights, const sol::table& animated,
                        std::shared_ptr<rpc::cloth::Job> job) const {
        return MeshJob(cut(sewn(name, std::move(job)), name, weights, animated));
    }

    // Sum the given facial targets of the skin into a movement for everything worn on this head.
    std::shared_ptr<rpc::HeadField> field(const sol::table& weights) const {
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
        return std::make_shared<rpc::HeadField>(points, moves);
    }

  private:
    using Pattern = std::shared_ptr<const cgltf_mesh>;

    Pattern named(const std::string& name) const {
        for (size_t i = 0; i < data->meshes_count; ++i) {
            const auto& mesh = data->meshes[i];
            if (mesh.name && name == mesh.name && mesh.primitives_count == 1) return {shared_from_this(), &mesh};
        }
        throw std::runtime_error("Missing mesh " + name);
    }

    // Cloth from the workshop.
    static Pattern sewn(const std::string& name, std::shared_ptr<rpc::cloth::Job> job) {
        const auto& mesh = job->mesh();
        if (name != mesh.name) throw std::invalid_argument("Wrong garment part");
        return {std::move(job), &mesh};
    }

    MeshJob::Work cut(const Pattern& pattern, const std::string& name, const sol::table& weights,
                      const sol::table& animated, bool projectionOnly = false) const {
        const auto& mesh = *pattern;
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
                                    weights.get_or("gather", 0.0f), weights.get_or("sculpted", 0.0f),
                                    weights.get_or("taut", 0.0f)};
        const rpc::FigureShape figure{
            weights.get_or("fullness", 0.0f), weights.get_or("belly", 0.0f), weights.get_or("hipWidth", 0.0f),
            weights.get_or("glutes", 0.0f), weights.get_or("thighSize", 0.0f), weights.get_or("armSize", 0.0f),
            weights.get_or("thighGap", 0.0f), weights.get_or("calfSize", 0.0f)};
        const sol::optional<rpc::SkinMesh*> foundation = weights["foundation"];
        const sol::optional<rpc::SkinMesh*> exposed = weights["jacketSkin"];
        const sol::optional<rpc::SkinMesh*> inside = weights["jacketInside"];
        const sol::optional<rpc::SkinMesh*> trousers = weights["jacketTrousers"];
        const sol::optional<rpc::SkinMesh*> skirt = weights["skirt"];
        const sol::optional<rpc::SkinMesh*> cinch = weights["cinch"];
        const rpc::ShirtFit fit{weights.get_or("outerSleeve", 0.0f), name.starts_with("dress"),
                                name.starts_with("upper") || name.starts_with("top"),
                                name.starts_with("openCoat") || name.starts_with("jacket"),
                                name.starts_with("bra") || name.starts_with("swimTop"),
                                inside && *inside ? (*inside)->front() : nullptr,
                                weights.get_or("jacketAllowance", 0.0f), name.starts_with("armwear"),
                                weights.get_or("overWaist", false), weights.get_or("trousers", false),
                                trousers && *trousers ? (*trousers)->hips() : nullptr,
                                inside && *inside ? (*inside)->shoulders() : nullptr,
                                name.starts_with("topTrim"),
                                weights.get_or("croppedJacket", false),
                                weights.get_or("build-incr", 0.0f) - weights.get_or("build-decr", 0.0f),
                                skirt && *skirt ? (*skirt)->lap() : nullptr,
                                name.starts_with("costume") ? .020f : 0,
                                weights.get_or("silhouette", false) || cinch,
                                shared<rpc::StrapBed>(weights, "strapBed"), arms(),
                                cinch && *cinch ? (*cinch)->cinch() : nullptr, name.starts_with("harness"),
                                weights.get_or("snugWaist", false), shared<rpc::HeadField>(weights, "headField"), projectionOnly,
                                weights.get_or("rolledWaist", false),
                                exposed && *exposed ? (*exposed)->front() : nullptr,
                                foundation && *foundation ? (*foundation)->front() : nullptr,
                                weights.get_or("conformity", 0.f)};
        const int pick = weights.get_or("picking", false) ? rpc::tattoos::partIndex(name) : -1;
        rpc::BodyLod* lod = nullptr;
#ifdef RPC_GPU
        if ((name == "skin" || name == "skinHead" || name == "skinHands") && weights.get_or("bodyLod", false))
            lod = &topologies[name];
#endif
        return [rig = shared_from_this(), pattern, targets = std::move(targets), channels, shape, fit, figure, pick,
                appliques = readAppliques(weights["appliques"]), hairy = weights.get_or("hairy", false), lod,
                simplify = weights.get_or("outfitLod", false)] {
            return std::make_shared<rpc::SkinMesh>(*pattern, targets, rig->data->skins[0].joints_count, channels, shape, fit,
                                                   figure, pick, appliques, hairy, lod, simplify);
        };
    }
    mutable std::unordered_map<std::string, rpc::BodyLod> topologies;
    rpc::Glb data;

    // One bit for every joint of both arms.
    std::uint64_t arms() const {
        std::uint64_t result = 0;
        const auto& skin = data->skins[0];
        static_assert(rpc::jointLimit <= 64);
        for (size_t i = 0; i < skin.joints_count; ++i) {
            const std::string_view name(skin.joints[i]->name);
            if (name.starts_with("upperarm") || name.starts_with("lowerarm")) result |= std::uint64_t{1} << i;
        }
        return result;
    }
};

using LiningJob = rpc::FitJob<rpc::MeshImage>;

// Fit the lining layers one after the other and rasterize each before the next.
LiningJob::Work lining(const sol::table& layers, const sol::table& weights, const sol::table& animated) {
    struct Layer {
        MeshJob::Work fit;
        unsigned dye;
        bool cloth, front;
        sol::optional<std::string> shape;
        std::vector<float> base;
    };
    std::vector<Layer> list;
    for (std::size_t i = 1, count = layers.size(); i <= count; ++i) {
        const sol::table layer = layers[i];
        const auto& rig = layer.get<Rig&>("rig");
        const auto name = layer.get<std::string>("name");
        const auto shape = layer.get<sol::optional<std::string>>("shape");
        list.push_back({rig.layer(name, weights, animated), layer.get<unsigned>("dye"), layer.get<bool>("cloth"),
                        layer.get_or("front", false), shape,
                        shape == "bandeau" ? rig.base(name) : std::vector<float>{}});
    }
    return [list = std::move(list)] {
        rpc::SheerMap map;
        for (const auto& [fit, dye, cloth, front, shape, base] : list) {
            auto silhouette = fit()->silhouette();
            silhouette.base = base;
            map.add(silhouette, dye, cloth, front, shape ? shape->c_str() : nullptr);
        }
        return std::make_shared<rpc::MeshImage>(map.image());
    };
}

using Hair = std::vector<std::unique_ptr<rpc::SkinMesh>>;
using HairJob = rpc::FitJob<Hair>;

// One call covers a whole figure: skins as {mesh, knit}, the meshes above them, and one row per hairy area.
HairJob::Work growth(const rpc::Pose& pose, const sol::table& skins, const sol::table& cloth, const sol::table& growth) {
    std::vector<rpc::hair::Skin> roots;
    for (std::size_t i = 1; i <= skins.size(); ++i) {
        const sol::table skin = skins[i];
        roots.push_back({skin.get<rpc::SkinMesh*>(1)->shape(), skin.get_or(2, -1.0f)});
    }
    std::vector<std::shared_ptr<const rpc::BodyShape>> covers;
    for (std::size_t i = 1; i <= cloth.size(); ++i)
        covers.push_back(cloth.get<rpc::SkinMesh*>(i)->shape());
    std::vector<rpc::hair::Growth> rows;
    for (std::size_t i = 1; i <= growth.size(); ++i) {
        const sol::table row = growth[i];
        const int area = row.get<int>("area");
        if (area < 1 || area > rpc::hair::areas) throw std::invalid_argument("Unknown area for body hair");
        rows.push_back({static_cast<rpc::hair::Area>(area - 1), row.get<int>("form"),
                        std::clamp(row.get<float>("length"), 0.0f, 0.25f), std::clamp(row.get<float>("curl"), 0.0f, 1.0f),
                        std::clamp(row.get<float>("lift"), 0.0f, 10.0f), std::clamp(row.get<float>("mess"), 0.0f, 1.0f),
                        row.get<std::uint32_t>("color")});
    }
    return [pose, roots = std::move(roots), covers = std::move(covers), rows = std::move(rows)] {
        return std::make_shared<Hair>(rpc::hair::grow(pose, roots, covers, rows));
    };
}

sol::table combed(sol::this_state state, const HairJob::Work& work) {
    sol::table result(state, sol::create);
    const auto hair = work();
    for (auto& mesh : *hair)
        result.add(finished(std::move(mesh)));
    return result;
}

// Name the joint that carries most of each point.
std::vector<int> mainBones(const rpc::BodyShape& shape) {
    std::vector<int> result;
    for (std::size_t i = 0; i < shape.weights.size(); i += 4) {
        const auto* weights = &shape.weights[i];
        result.push_back(static_cast<int>(shape.joints[i + (std::max_element(weights, weights + 4) - weights)]));
    }
    return result;
}

// One call covers a whole figure: layers as {mesh, rank}, seen from evenly spaced sides with the camera tilted down.
// Only meshes of a figure with body hair keep the shape this needs.
sol::table findClipping(sol::this_state state, rpc::Pose& pose, const sol::table& worn, int sides, float tilt) {
    std::vector<rpc::WornLayer> layers;
    for (std::size_t i = 1; i <= worn.size(); ++i) {
        const sol::table layer = worn[i];
        const auto& shape = layer.get<rpc::SkinMesh*>(1)->shape();
        if (!shape) throw std::invalid_argument("The mesh did not keep its shape");
        layers.push_back({layer.get<int>(2), pose.carry(shape->positions, shape->joints, shape->weights),
                          mainBones(*shape), shape->loose, shape->indices});
    }
    sol::table result(state, sol::create);
    for (int side = 0; side < sides; ++side) {
        const float yaw = 2 * PI * side / sides;
        const Vector3 view{std::sin(yaw) * std::cos(tilt), -std::sin(tilt), std::cos(yaw) * std::cos(tilt)};
        for (const auto& spot : rpc::findCrossings(layers, pose.parents(), view))
            result.add(result.create_with("inner", spot.inner + 1, "outer", spot.outer + 1, "area", spot.area, "gap",
                                          spot.gap, "x", spot.place.x, "y", spot.place.y, "z", spot.place.z, "yaw", yaw));
    }
    return result;
}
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

Surface::Surface(const Surface& cloth, Image below) : map(cloth.map), sheet(std::make_shared<Map>()) {
#ifdef RPC_GPU
    *sheet = gpu::MeshTexture(gpu::uploadTexture(below, false));
#else
    sheet->texture = LoadTextureFromImage(below);
    if (!IsTextureValid(sheet->texture)) throw std::runtime_error("Could not upload sheer map");
    GenTextureMipmaps(&sheet->texture);
    SetTextureFilter(sheet->texture, TEXTURE_FILTER_TRILINEAR);
#endif
}

Surface::Surface(const std::string& path, int body, const std::string& code) {
    MeshImage pixels(photos.take(path));
    if (!IsImageValid(pixels.image)) throw std::runtime_error("Could not load texture " + path);
    upload(pixels.image, body, code);
}

// Dragging a stencil rebuilds the same skin every frame. Decoding its photographs would take most of that time.
namespace {
std::map<std::string, std::unique_ptr<MeshImage>> fittings;

Image fitting(const std::string& path) {
    auto& skin = fittings[path];
    if (!skin) skin = std::make_unique<MeshImage>(LoadImage(path.c_str()));
    return ImageCopy(skin->image);
}
} // namespace

void Surface::forget() {
    fittings.clear();
}

// Only an empty path selects the illustrated torso. Never use a skin texture for that part.
Surface::Surface(const std::string& path, int body, const std::string& code, const InkCanvas& layers,
                 const InkCanvas& draft, bool pending) {
    MeshImage pixels(path.empty() ? GenImageColor(InkCanvas::side, InkCanvas::side, WHITE)
                     : pending ? fitting(path)
                               : photos.take(path));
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

std::tuple<float, float, float, float, float, float, float> Pose::frame(const std::string& name, float x, float y,
                                                                         float z) {
    const auto transform = matrix(name);
    const auto p = Vector3Transform({x, y, z}, transform);
    const auto q = QuaternionFromMatrix(transform);
    return {p.x, p.y, p.z, q.x, q.y, q.z, q.w};
}

std::vector<Vector3> Pose::carry(const std::vector<float>& positions, const std::vector<float>& bones,
                                 const std::vector<float>& weights) {
    update();
    std::vector<Vector3> result(positions.size() / 3);
    for (std::size_t i = 0; i < result.size(); ++i) {
        const Vector3 point{positions[3 * i], positions[3 * i + 1], positions[3 * i + 2]};
        for (std::size_t j = 4 * i; j < 4 * i + 4; ++j)
            if (weights[j] != 0)
                result[i] += Vector3Transform(point, matrices[static_cast<std::size_t>(bones[j])]) * weights[j];
    }
    return result;
}

std::vector<int> Pose::parents() const {
    std::vector<int> result;
    for (const auto& joint : joints)
        result.push_back(joint.parent);
    return result;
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
    cloth::bind(lua);
    lua.set_function("growHair", [](sol::this_state state, const Pose& pose, const sol::table& skins, const sol::table& cloth,
                                    const sol::table& rows) { return combed(state, growth(pose, skins, cloth, rows)); });
    lua.new_usertype<HairJob>("HairJob", "new", sol::factories([](const Pose& pose, const sol::table& skins,
                                                                  const sol::table& cloth, const sol::table& rows) {
                                  return HairJob(growth(pose, skins, cloth, rows));
                              }),
                              "ready", &HairJob::ready, "take", [](const HairJob& job, sol::this_state state) {
                                  return combed(state, [&job] { return job.get(); });
                              });
    lua.new_usertype<MeshJob>("MeshJob", sol::no_constructor, "ready", &MeshJob::ready, "take",
                              [](const MeshJob& job) { return finished(job.get()); });
    lua.new_usertype<LiningJob>("LiningJob", "new", sol::factories([](const sol::table& layers, const sol::table& weights,
                                                                      const sol::table& animated) {
                                    return LiningJob(lining(layers, weights, animated));
                                }),
                                "ready", &LiningJob::ready, "take", [](const LiningJob& job, const Surface& texture) {
                                    return std::make_unique<Surface>(texture, job.get()->image);
                                });
    lua.set_function("findClipping", findClipping);
    lua.set_function("girth", [](const Pose& pose, const sol::table& worn, const std::string& from, const std::string& to,
                                 float start, float stop, int rows, int sides) {
        std::vector<const SkinMesh*> meshes;
        for (std::size_t i = 1; i <= worn.size(); ++i)
            meshes.push_back(worn.get<SkinMesh*>(i));
        return sol::as_table(girth(pose, meshes, from, to, start, stop, rows, sides));
    });
    lua.set_function("outfitLodLoad", outfitLodLoad);
    lua.new_usertype<InkLoader>("InkLoader", sol::constructors<InkLoader()>(), "append", &InkLoader::append,
                                "take", &InkLoader::take, "cancel", &InkLoader::cancel, "load", &InkLoader::load);
    lua.new_usertype<InkCanvas>("InkCanvas", sol::constructors<InkCanvas()>(), "append", &InkCanvas::append,
                                "stack", &InkCanvas::stack, "touches", &InkCanvas::touches);
    lua.new_usertype<Surface>("Surface",
                              sol::constructors<Surface(const std::string&), Surface(int, const std::string&),
                                                Surface(const std::string&, int, const std::string&),
                                                Surface(const std::string&, int, const std::string&,
                                                        const InkCanvas&, const InkCanvas&, bool)>(),
                              "lined", [](const Surface& texture, const sol::table& layers, const sol::table& weights, const sol::table& animated) {
                                  return std::make_unique<Surface>(texture, lining(layers, weights, animated)()->image);
                              },
                              "prepare", [](const std::string& path) { return photos.prepare(path); },
                              "trim", [] { return photos.trim(); },
                              "load", [] { return photos.load(); },
                              "release", &Surface::release,
                              "patterns", &Surface::patterns, "forget", &Surface::forget);
    lua.new_usertype<StrapBed>("StrapBed", sol::factories([](int body, bool covered) {
                                   return std::make_shared<StrapBed>(body, covered);
                               }), "add",
                               [](StrapBed& bed, const SkinMesh& layer) { bed.add(layer.silhouette()); }, "reach",
                               &StrapBed::reach);
    lua.new_usertype<SkinMesh>("SkinMesh", sol::no_constructor, "pick", &SkinMesh::pick,
                               "locate", &SkinMesh::locate,
#ifdef RPC_GPU
                               "distantTriangles", &SkinMesh::distantTriangles, "triangles", &SkinMesh::triangles, "lodReady", &SkinMesh::lodReady,
#endif
                               "hangs", &SkinMesh::hangs, "short", &SkinMesh::shortened, "flare", &SkinMesh::flare,
                               "hem", &SkinMesh::hem);
    lua.new_usertype<Pose>("Pose", sol::no_constructor, "rotate", &Pose::rotate, "turn", &Pose::turn, "pivot",
                           sol::resolve<std::tuple<float, float, float>(const std::string&) const>(&Pose::pivot),
                           "point", &Pose::point, "frame", &Pose::frame, "orientation", &Pose::orientation, "blend", &Pose::blend);
    lua.new_usertype<HeadField>("HeadField", sol::no_constructor, "at",
                                [](const HeadField& field, float x, float y, float z) {
                                    const auto move = field.at({x, y, z});
                                    return std::make_tuple(move.x, move.y, move.z);
                                });
    using RigJob = FitJob<Rig>;
    lua.new_usertype<RigJob>("RigJob", "new", sol::factories([](const std::string& path) {
                                 return RigJob([path] { return std::make_shared<Rig>(path); });
                             }),
                             "ready", &RigJob::ready, "take", &RigJob::get);
    lua.new_usertype<Rig>("Rig", "new", sol::factories([](const std::string& path) { return std::make_shared<Rig>(path); }),
                          "has", &Rig::has, "part", &Rig::part, "start", &Rig::start, "sew", &Rig::sew, "startSewing",
                          &Rig::startSewing, "pose", &Rig::pose, "field", &Rig::field);
}
} // namespace rpc
