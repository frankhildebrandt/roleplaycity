#include "rig.hpp"
#include "body_lod.hpp"

#include "arm_room.hpp"
#include "cinch.hpp"
#include "body_hair.hpp"
#include "body_shape.hpp"
#include "figure_shape.hpp"
#include "glb.hpp"
#include "head_field.hpp"
#include "hip_room.hpp"
#include "jacket_fit.hpp"
#include "jacket_fringe.hpp"
#include "jacket_panel.hpp"
#include "lap_fit.hpp"
#include "shirt_fit.hpp"
#include "skirt_fit.hpp"
#include "strap_bed.hpp"
#include "waist_fit.hpp"
#include "torso_detail.hpp"
#include "torso_shape.hpp"
#ifndef RPC_GPU
#include <rlgl.h>
#endif

#include <algorithm>
#include <mutex>
#include <stdexcept>
#include <string_view>

namespace {
using rpc::unpack;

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

// Set the garment's rise on the neutral block. Both layers then receive the same body changes.
void fitWaist(const cgltf_mesh& mesh, std::vector<float>& targets, int body,
              std::vector<float>& positions, std::vector<float>& normals, float inset) {
    for (size_t i = 0; i < targets.size(); ++i) {
        const std::string_view name(mesh.target_names[i]);
        if (targets[i] <= 0 || (name != "underShirt" && name != "backEase")) continue;
        deform(positions, normals, mesh.primitives[0].targets[i], targets[i]);
        targets[i] = 0;
    }
    rpc::flattenWaist(positions, body, inset);
}

// Free panels store the height of the hip as their negative first coordinate. Other cloth returns zero.
float pelvis(const std::vector<float>& uv) {
    for (size_t i = 0; i < uv.size(); i += 2)
        if (uv[i] < -0.75f) return -uv[i];
    return 0;
}

// A short skirt covers no more than the kneecap. Free panels store the height of the knee as their negative second
// coordinate.
bool endsAtKnee(const std::vector<float>& positions, const std::vector<float>& uv) {
    for (size_t i = 0; i < uv.size(); i += 2)
        if (uv[i] < -0.75f && positions[i / 2 * 3 + 1] < -uv[i + 1] - 0.04f) return false;
    return true;
}

// Half the width of a skirt where a bag hangs beside it, from the lowered hand down to below the knee.
float besideThigh(const std::vector<float>& positions, float hip) {
    float width = 0;
    for (size_t i = 0; i < positions.size(); i += 3) {
        const float drop = hip - positions[i + 1];
        if (drop > 0.14f && drop < 0.46f && std::abs(positions[i + 2]) < 0.16f) width = std::max(width, std::abs(positions[i]));
    }
    return width;
}

// The free panels of a skirt keep their seated shape in the first morph. Faces never share that mesh. The next two
// hold the same cloth around crossed legs, once for each leg, and the last one the share of the right leg.
void layOnLap(std::array<std::vector<float>, 2 * rpc::morphCount>& deltas, const std::vector<float>& positions,
              const std::vector<float>& normals, const std::vector<float>& uv, const rpc::LapFit& lap) {
    for (size_t slot = 0; slot < 2 * rpc::morphCount - 1; ++slot) deltas[slot].resize(positions.size());
    for (size_t i = 0; i < positions.size(); i += 3) {
        if (uv[i / 3 * 2] >= -0.75f) continue;
        const rpc::Offset point{positions[i], positions[i + 1], positions[i + 2]};
        const rpc::Offset normal{normals[i], normals[i + 1], normals[i + 2]};
        const auto keep = [&](size_t slot, const std::array<rpc::Offset, 2>& way) {
            std::copy_n(&way[0].x, 3, &deltas[slot][i]);
            std::copy_n(&way[1].x, 3, &deltas[slot + rpc::morphCount][i]);
        };
        const auto crossed = lap.crossed(point, normal);
        keep(0, lap.at(point, normal));
        keep(1, {crossed.right, crossed.rightTurn});
        keep(2, {crossed.left, crossed.leftTurn});
        deltas[3][i] = crossed.share;
    }
}

// Mark the points that shaders/person.vs moves on top of the joints: free skirt panels and hanging edges.
std::vector<unsigned char> loosePoints(const std::vector<float>& uv, const std::vector<float>& drape) {
    std::vector<unsigned char> loose(uv.size() / 2);
    for (size_t i = 0; i < loose.size(); ++i)
        loose[i] = uv[2 * i] < -0.75f || (!drape.empty() && drape[3 * i + 1] > 0);
    return loose;
}

// The share of both arms in one vertex sets a sleeve apart from the trunk.
float armShare(const std::vector<float>& joints, const std::vector<float>& weights, size_t vertex, std::uint64_t arms) {
    float share = 0;
    for (size_t i = 4 * vertex; i < 4 * vertex + 4; ++i)
        if (arms >> int(joints[i]) & 1) share += weights[i];
    return share;
}

// Pull loose cloth in below a harness. Sleeves hang beside it and keep their shape.
void gather(std::vector<float>& positions, std::vector<float>& normals, const std::vector<float>& joints,
            const std::vector<float>& weights, const rpc::ShirtFit& fit) {
    const auto before = positions, turned = normals;
    fitField(positions, normals, *fit.cinch);
    for (size_t i = 0; i < positions.size(); ++i) {
        const float share = armShare(joints, weights, i / 3, fit.arms);
        positions[i] += share * (before[i] - positions[i]);
        normals[i] += share * (turned[i] - normals[i]);
    }
}
} // namespace

rpc::SkinMesh::SkinMesh(const cgltf_mesh& mesh, std::vector<float> targets, int jointCount,
                        const MorphChannels& channels, TorsoShape shape, ShirtFit fit, FigureShape figure, int pickPart,
                        const Appliques& appliques, bool keepShape, BodyLod* lod, bool simplify) {
    const auto& part = mesh.primitives[0];
    const auto* base = cgltf_find_accessor(&part, cgltf_attribute_type_position, 0);
    if (!base || !base->count || base->count > 65535 || part.type != cgltf_primitive_type_triangles ||
        !part.indices || !part.indices->count || targets.size() > part.targets_count ||
        part.indices->component_type != cgltf_component_type_r_16u || part.indices->count % 3 != 0 ||
        part.indices->count > 3000000 || jointCount < 1 || jointCount > jointLimit)
        throw std::runtime_error("Unsupported skinned mesh");
    auto read = [&](cgltf_attribute_type type, cgltf_type format) {
        return unpack(cgltf_find_accessor(&part, type, 0), base->count, format);
    };
    auto positions = unpack(base, base->count, cgltf_type_vec3);
    auto normals = read(cgltf_attribute_type_normal, cgltf_type_vec3);
    std::vector<float> rest;
    if (keepShape) rest = positions;
    auto uv = read(cgltf_attribute_type_texcoord, cgltf_type_vec2);
    std::vector<float> secondary;
    if (const auto* data = cgltf_find_accessor(&part, cgltf_attribute_type_texcoord, 1))
        secondary = unpack(data, base->count, cgltf_type_vec2);
    if (fit.shirt) lowest = shirt::hemRise(positions, shape.body);
    const bool lining = fit.sleeve != 0 && !fit.armwear && !(fit.skin && fit.sleeve > 0);
    std::vector<float> mask, fringe;
    for (size_t a = 0; a < part.attributes_count; ++a) {
        const auto& attribute = part.attributes[a];
        if (!attribute.name) continue;
        const std::string_view name(attribute.name);
        if (name == "_DETAIL") mask = unpack(attribute.data, base->count, cgltf_type_vec3);
        if (name == "_DRAPE" && !lining) {
            mask = unpack(attribute.data, base->count, cgltf_type_vec3);
            looseWidth = fit.shirt ? shirt::hemWidth(positions, mask, shape.body) : 0.0f;
            // Restore the signed origin on pinned vertices before the torso interpolates any edges.
            for (size_t i = 0; i < mask.size(); i += 3)
                if (mask[i + 1] == 0) mask[i] = mask[i + 2] = 128.0f / 255.0f;
        }
        if (fit.jacket && name == "_FRINGE") fringe = unpack(attribute.data, base->count, cgltf_type_vec2);
    }
    // The plain torso carries no detail. Without a mask the skin shader would flush it all over.
    if (mask.empty() && mesh.name && std::string_view(mesh.name) == "torso17") mask.assign(positions.size(), 0.0f);
    auto weights = read(cgltf_attribute_type_weights, cgltf_type_vec4);
    auto joints = read(cgltf_attribute_type_joints, cgltf_type_vec4);
    if (std::any_of(joints.begin(), joints.end(), [=](float n) { return !(n >= 0 && n < jointCount); }))
        throw std::runtime_error("Invalid joint index");
    std::vector<unsigned short> indices(part.indices->count);
    if (cgltf_accessor_unpack_indices(part.indices, indices.data(), 2, indices.size()) != indices.size() ||
        *std::max_element(indices.begin(), indices.end()) >= base->count)
        throw std::runtime_error("Invalid triangle indices");
#ifdef RPC_GPU
    if (lod && appliques.empty()) {
        static std::mutex guard;
        const std::lock_guard lock(guard);
        if (!lod->valid()) *lod = std::async(std::launch::async, bodyLod, positions, normals, indices, std::span<const unsigned>{}).share();
        topology = *lod;
    }
#endif
    clearAppliques(positions, indices, appliques);
    const auto sewn = appliques.empty() ? std::vector<float>{} : positions;
    std::pair<std::vector<float>, std::vector<float>> neutral;
    if (fit.bed) neutral = {positions, normals};
    tuckShirt(positions, shape.body, fit, fit.armwear && looseWidth ? std::span(mask) : std::span<float>{});
    if (lining) jacketLining(positions, mask, shape.body);
    const float hem = fit.over && looseWidth ? shirt::hemWidth(positions, {}, shape.body) : 0;
    if (fit.covered) fitWaist(mesh, targets, shape.body, positions, normals, fit.skin ? shirt::inset : 0);
    if (fit.snug) fitField(positions, normals, SnugWaist(shape.body));
    if (fit.rolled) fitField(positions, normals, RolledWaist(shape.body));
    for (size_t i = 0; i < targets.size(); ++i)
        if (targets[i] > 0) deform(positions, normals, part.targets[i], targets[i]);
    if (fit.head) fitField(positions, normals, *fit.head);

    std::array<std::vector<float>, 2 * morphCount> deltas;
    for (size_t i = 0; i < channels.targets.size(); ++i) {
        if (channels.targets[i] < 0) continue;
        if (static_cast<size_t>(channels.targets[i]) >= part.targets_count)
            throw std::runtime_error("Invalid animated morph target");
        const auto& target = part.targets[channels.targets[i]];
        for (size_t a = 0; a < target.attributes_count; ++a) {
            const auto& attribute = target.attributes[a];
            if (attribute.type == cgltf_attribute_type_position)
                deltas[i] = unpack(attribute.data, base->count, cgltf_type_vec3);
            if (attribute.type == cgltf_attribute_type_normal)
                deltas[i + morphCount] = unpack(attribute.data, base->count, cgltf_type_vec3);
        }
    }

    if (!deltas[0].empty())
        for (const auto& [target, weight] : channels.closing)
            deform(deltas[0], deltas[morphCount], part.targets[target], weight);

    std::vector<float> light;
    if (const TorsoField torso(shape); torso.open()) {
        const TorsoDetail detail(positions, indices, torso);
        detail.extend(normals, 3);
        detail.extend(rest, 3);
        detail.extend(uv, 2);
        detail.extend(secondary, 2);
        detail.extend(mask, 3);
        detail.extend(fringe, 2);
        detail.extend(neutral.first, 3);
        detail.extend(neutral.second, 3);
        for (auto& delta : deltas)
            detail.extend(delta, 3);
        detail.rig(joints, weights);
        light = detail.light();
    }
    fitTorso(positions, normals, shape);
    if (shape.body == 1 || shape.body == 2) {
        const FigureField field(shape.body, figure);
        if (fit.jacket) JacketFront(positions, indices).bind(positions, uv, field);
        const float hip = pelvis(uv);
        if (uv[0] < -0.75f)
            fitField(positions, normals, SkirtField(field, -uv[0]));
        else
            fitField(positions, normals, field);
        if (hip > 0) {
            if (!fit.lap) seat = std::make_shared<LapFit>(shape.body, hip, field, fit.build, fit.underlay, positions, uv,
                                                          indices);
            aboveKnee = endsAtKnee(positions, uv);
            skirtWidth = besideThigh(positions, hip);
            layOnLap(deltas, positions, normals, uv, fit.lap ? *fit.lap : *seat);
        }
    }
    if (fit.harness && !fit.bed) grip = std::make_shared<Cinch>(shape.body, positions, indices);
    if (fit.cinch) gather(positions, normals, joints, weights, fit);
    if (fit.foundation) fit.foundation->cover(positions, normals, indices, fit.conformity);
    if (!fit.jacket && fit.exposed && fit.under) {
        JacketPanel cloth(shape.body, positions, indices, true);
        cloth.settle(fit.under.get(), 0, fit.exposed.get());
        fitField(positions, normals, cloth);
    }
    const bool bra = shape.body == 2 && fit.fitted && shape.sculpted >= 1;
    if (lining || bra || (shape.body == 2 && fit.shirt) || (shape.sculpted >= 1 && mesh.name && std::string_view(mesh.name) == "torsoBare"))
        panel = std::make_shared<JacketPanel>(shape.body, positions, indices);
    if (bra) panel->measureWrap(positions, indices, false);
    if (panel && fit.foundation) panel->include(*fit.foundation);
    if (fit.jacket && fit.allowance > 0) {
        JacketPanel drape(shape.body, positions, indices, true);
        drape.settle(fit.under.get(), fit.allowance, fit.exposed.get());
        // Keep outward clearance when closing and check the new position across the chest.
        for (size_t i = 0; i < positions.size() / 3; ++i) {
            const float* p = &positions[3 * i];
            const float shift = drape.at({p[0], p[1], p[2]}).z;
            float& zip = uv[2 * i + 1];
            zip -= fit.exposed ? std::max(0.f, shift) : shift;
            if (fit.exposed && p[2] < -.08f) {
                const Offset closed{p[0] + uv[2 * i], p[1], p[2] + shift + zip};
                const float surface = std::max(fit.exposed->at(closed).z, fit.under ? fit.under->at(closed).z : 0.f);
                if (surface > 0) zip -= std::clamp(closed.z + surface + .006f, 0.f, .045f);
            }
        }
        fitField(positions, normals, drape);
    }
    if (fit.shirt && fit.sleeve < 0) shoulder = std::make_shared<ArmRoom>(shape.body, positions, indices);
    if (fit.jacket && fit.shoulders) {
        ArmRoom room(shape.body, positions, indices, true);
        room.settle(*fit.shoulders);
        fitField(positions, normals, room);
    }
    if (fit.trousers) outline = std::make_shared<HipRoom>(shape.body, positions, indices, false, uv[0] < -0.75f);
    if (fit.jacket && fit.over) {
        HipRoom room(shape.body, positions, indices, true);
        room.settle(*fit.over);
        fitField(positions, normals, room);
        if (hem > 0 && room.side() > 0) looseWidth = hem + room.side();
    }
    if (!fringe.empty()) hangFringe(positions, uv, fringe, normals);
    if (fit.bed) fit.bed->settle(positions, normals, neutral.first, neutral.second, uv);
    // A lining only projects its silhouette. A harness needs the silhouette and the drawable mesh.
    if (fit.projectionOnly || fit.silhouette) {
        outer.arm.reserve(weights.size() / 4);
        outer.relief.reserve(secondary.size() / 2);
        for (size_t i = 0; i < weights.size() / 4; ++i) outer.arm.push_back(armShare(joints, weights, i, fit.arms));
        for (size_t i = 0; i < secondary.size(); i += 2)
            outer.relief.push_back(secondary[i] >= 0.5f && secondary[i] < 4.5f ? 1.0f : 0.6f);
        if (fit.projectionOnly) {
            outer.positions = std::move(positions);
            outer.indices = std::move(indices);
            return;
        }
        outer.positions = positions;
        outer.indices = indices;
    }
    layAppliques({positions, normals, uv, secondary, mask, light, joints, weights, deltas, indices}, sewn, appliques);
    if (mask.empty() && !light.empty()) mask.resize(positions.size(), 1.0f);
    std::vector<Color> colors;
    colors.reserve(mask.size() / 3);
    for (size_t i = 0; i < mask.size(); i += 3)
        colors.push_back(ColorFromNormalized({mask[i], mask[i + 1], mask[i + 2], light.empty() ? 1 : light[i / 3]}));

    if (keepShape)
        source.reset(new BodyShape{std::move(rest), positions, normals, joints, weights, indices,
                                   loosePoints(uv, looseWidth ? mask : std::vector<float>{})});

    if (pickPart >= 0) pickData.reset(new Picking{shape.body, pickPart, positions, uv, joints, weights, indices});
    const bool simple = simplify && !lod && pickPart < 0 && appliques.empty() && indices.size() >= 3 * 256;
    draft.reset(new Draft{std::move(positions), std::move(normals), std::move(uv), std::move(secondary), std::move(mask),
                          std::move(joints), std::move(weights), std::move(colors), std::move(indices), std::move(deltas),
                          simple});
}

// Tufts have no targets of their own. Their roots already sit on the finished figure.
rpc::SkinMesh::SkinMesh(hair::Tufts tufts, std::vector<unsigned short> indices) {
    if (tufts.positions.empty() || tufts.size() > 65535) throw std::runtime_error("Unsupported number of hairs");
    draft.reset(new Draft{std::move(tufts.positions), std::move(tufts.normals), std::move(tufts.uv),
                          std::move(tufts.tangents), {}, std::move(tufts.joints), std::move(tufts.weights),
                          std::move(tufts.colors), std::move(indices), {}, false});
}

void rpc::SkinMesh::finish() {
    const auto from = std::move(draft);
    if (!from) return;
#ifdef RPC_GPU
    Mesh gpu{};
#endif
    gpu.vertexCount = static_cast<int>(from->positions.size() / 3);
    gpu.triangleCount = static_cast<int>(from->indices.size() / 3);
    gpu.vertices = from->positions.data();
    gpu.normals = from->normals.data();
    gpu.texcoords = from->uv.data();
    gpu.texcoords2 = from->secondary.empty() ? nullptr : from->secondary.data();
    gpu.colors = from->colors.empty() ? nullptr : &from->colors.front().r;
    gpu.boneWeights = from->weights.data();
    upload(gpu, *from);
#ifdef RPC_GPU
    originalTriangles = gpu.triangleCount;
    if (from->simplify)
        topology = outfitLod(std::move(from->positions), std::move(from->normals), std::move(from->indices),
                             std::move(from->secondary), std::move(from->drape), std::move(from->joints),
                             std::move(from->weights));
#endif
}

// Borrow the arrays only until the buffers are filled.
void rpc::SkinMesh::upload(Mesh& data, Draft& from) {
    auto& joints = from.joints;
    auto& indices = from.indices;
    const auto& deltas = from.deltas;
#ifdef RPC_GPU
    data.indices = indices.data();
    buffer = rpc::gpu::MeshBuffer(data, joints, deltas);
#else
    std::vector<unsigned char> bones(joints.begin(), joints.end());
    data.boneIndices = bones.data();
    // DrawMesh selects indexed rendering by the presence of the CPU index buffer.
    data.indices = static_cast<unsigned short*>(MemAlloc(indices.size() * sizeof(unsigned short)));
    if (!data.indices) throw std::bad_alloc();
    std::copy(indices.begin(), indices.end(), data.indices);
    UploadMesh(&data, false);
    data.vertices = data.normals = data.texcoords = data.texcoords2 = data.boneWeights = nullptr;
    data.boneIndices = nullptr;
    data.colors = nullptr;
    // The element buffer uses no vertex attribute. Slot 6 is available alongside 9 through 15.
    constexpr std::array<unsigned int, 2 * morphCount> slots{9, 10, 11, 12, 13, 14, 15, 6};
    rlEnableVertexArray(data.vaoId);
    for (size_t i = 0; i < buffers.size(); ++i) {
        if (deltas[i].empty()) continue;
        const auto slot = slots[i];
        buffers[i] = rlLoadVertexBuffer(deltas[i].data(), deltas[i].size() * sizeof(float), false);
        rlSetVertexAttribute(slot, 3, RL_FLOAT, false, 0, 0);
        rlEnableVertexAttribute(slot);
    }
    rlDisableVertexArray();
    rlDisableVertexBuffer();
#endif
}

#ifdef RPC_GPU
int rpc::SkinMesh::distantTriangles() const {
    if (!topology.valid() || !lodReady()) return 0;
    return static_cast<int>(topology.get().size() / 3);
}

const rpc::gpu::MeshBuffer& rpc::SkinMesh::mesh(bool distant) const {
    if (!distant) return buffer;
    if (!reduced && distantTriangles()) reduced = std::make_unique<gpu::MeshBuffer>(buffer, topology.get());
    return reduced ? *reduced : buffer;
}

rpc::SkinMesh::~SkinMesh() = default;
#else
rpc::SkinMesh::~SkinMesh() {
    for (auto buffer : buffers)
        if (buffer) rlUnloadVertexBuffer(buffer);
    UnloadMesh(gpu);
}
#endif
