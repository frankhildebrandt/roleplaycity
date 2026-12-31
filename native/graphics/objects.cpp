#include "objects.hpp"
#include "gpu/mesh_image.hpp"

#include <algorithm>
#include <cmath>
#include <limits>
#include <string_view>
#include <utility>

namespace {
// Convert linear glTF factors to the display-space palette used by the world shader.
unsigned char channel(float factor) {
    const auto v = std::clamp(factor, 0.0f, 1.0f);
    const auto s = v < 0.0031308f ? 12.92f * v : 1.055f * std::pow(v, 1.0f / 2.4f) - 0.055f;
    return static_cast<unsigned char>(std::lround(s * 255));
}

// Only the importer's named, one-sided material opts in. Keep opacity linear and reserve 255 for solids.
unsigned char opacity(const cgltf_material& material) {
    if (material.alpha_mode != cgltf_alpha_mode_blend) return 255;
    const auto& pbr = material.pbr_metallic_roughness;
    const float alpha = pbr.base_color_factor[3];
    if (!material.name || std::string_view(material.name) != "RPC_thin_glass" || material.double_sided ||
        !(alpha > 0 && alpha < 1) || pbr.metallic_factor != 0 || pbr.base_color_texture.texture ||
        pbr.metallic_roughness_texture.texture || material.normal_texture.texture ||
        material.occlusion_texture.texture || material.emissive_texture.texture ||
        std::ranges::any_of(material.emissive_factor, [](float channel) { return channel != 0; }))
        throw std::runtime_error("Invalid thin glass. Run import_asset.py first");
    return static_cast<unsigned char>(std::clamp(std::lround(255 * alpha), 1L, 254L));
}

// The importer guarantees that an emissive texture is the base colour texture.
Vector3 emitted(const cgltf_material& material) {
    const float strength =
        material.has_emissive_strength ? material.emissive_strength.emissive_strength : 1.0f;
    const auto& factor = material.emissive_factor;
    return {factor[0] * strength, factor[1] * strength, factor[2] * strength};
}

const cgltf_image* imageOf(const cgltf_texture_view& view) {
    if (!view.texture) return nullptr;
    if (!view.texture->image) throw std::runtime_error("Missing texture image");
    return view.texture->image;
}

// The importer guarantees that occlusion, roughness and metal share one image.
void dress(rpc::StaticModel::Part& part, const cgltf_material& material) {
    const auto& pbr = material.pbr_metallic_roughness;
    const auto& tint = pbr.base_color_factor;
    part.doubleSided = material.double_sided;
    part.glow = emitted(material);
    part.tint = {channel(tint[0]), channel(tint[1]), channel(tint[2]), opacity(material)};
    part.images = {imageOf(pbr.base_color_texture), imageOf(material.normal_texture),
                   imageOf(pbr.metallic_roughness_texture)};
    part.body = {pbr.roughness_factor, pbr.metallic_factor,
                 part.images[rpc::StaticModel::normalMap] ? material.normal_texture.scale : 0.0f,
                 material.occlusion_texture.texture ? material.occlusion_texture.scale : 0.0f};
}

// The second texture coordinates of the parts that the wind moves.
std::vector<float> marks(const rpc::Cloth& cloth, const std::vector<float>& vertices) {
    std::vector<float> held;
    if (cloth.kind == rpc::Cloth::none) return held;
    held.reserve(vertices.size() / 3 * 2);
    for (size_t i = 0; i < vertices.size(); i += 3) {
        const auto mark = cloth.mark(Vector3{vertices[i], vertices[i + 1], vertices[i + 2]});
        held.insert(held.end(), {mark.x, mark.y});
    }
    return held;
}

auto upload(const cgltf_primitive& part, bool textured, const rpc::Cloth& cloth, BoundingBox& box) {
    const auto* base = cgltf_find_accessor(&part, cgltf_attribute_type_position, 0);
    const auto* index = part.indices;
    if (!base || base->count == 0 || base->count > 65535 || part.type != cgltf_primitive_type_triangles ||
        !index || index->component_type != cgltf_component_type_r_16u || index->count % 3 || !index->count ||
        index->count > 3000000)
        throw std::runtime_error("Invalid static primitive. Run import_asset.py first");
    auto vertices = rpc::unpack(base, base->count, cgltf_type_vec3);
    for (size_t i = 0; i < vertices.size(); i += 3) {
        const Vector3 point{vertices[i], vertices[i + 1], vertices[i + 2]};
        box = {Vector3Min(box.min, point), Vector3Max(box.max, point)};
    }
    auto normals =
        rpc::unpack(cgltf_find_accessor(&part, cgltf_attribute_type_normal, 0), base->count, cgltf_type_vec3);
    std::vector<float> uv;
    if (textured)
        uv = rpc::unpack(cgltf_find_accessor(&part, cgltf_attribute_type_texcoord, 0), base->count,
                         cgltf_type_vec2);
    auto held = marks(cloth, vertices);
    Mesh gpu{};
    gpu.vertexCount = static_cast<int>(base->count);
    gpu.triangleCount = static_cast<int>(index->count / 3);
    gpu.vertices = vertices.data();
    gpu.normals = normals.data();
    gpu.texcoords = uv.empty() ? nullptr : uv.data();
    gpu.texcoords2 = held.empty() ? nullptr : held.data();
    gpu.indices = static_cast<unsigned short*>(MemAlloc(index->count * sizeof(unsigned short)));
    if (!gpu.indices) throw std::bad_alloc();
    if (cgltf_accessor_unpack_indices(index, gpu.indices, sizeof(unsigned short), index->count) !=
            index->count ||
        *std::max_element(gpu.indices, gpu.indices + index->count) >= base->count) {
        MemFree(gpu.indices);
        throw std::runtime_error("Invalid static mesh indices");
    }
#ifdef RPC_GPU
    std::unique_ptr<unsigned short, decltype(&MemFree)> indices(gpu.indices, MemFree);
    return rpc::gpu::MeshBuffer(gpu);
#else
    UploadMesh(&gpu, false);
    gpu.vertices = gpu.normals = gpu.texcoords = gpu.texcoords2 = nullptr;
    return gpu;
#endif
}
} // namespace

namespace rpc {
StaticModel::StaticModel(const std::string& path, Cloth cloth) : data(loadGlb(path)), cloth(cloth) {
    if (data->skins_count || data->meshes_count == 0 || data->meshes_count > levels.size())
        throw std::runtime_error("Expected an imported static model in " + path);
}

StaticModel::~StaticModel() {
    release();
}

void StaticModel::release() {
#ifdef RPC_GPU
    levels = {};
#else
    for (auto& level : levels) {
        for (auto& part : level.parts)
            UnloadMesh(part.mesh);
        level = {};
    }
    for (auto& pair : textures)
        UnloadTexture(pair.second);
#endif
    textures.clear();
    data.reset();
}

StaticModel::Map StaticModel::load(const cgltf_image& image) {
#ifdef RPC_GPU
    if (const auto it = textures.find(&image); it != textures.end()) return it->second.get();
#else
    if (const auto it = textures.find(&image); it != textures.end()) return it->second;
#endif
    const auto* view = image.buffer_view;
    if (!view || !image.mime_type || view->size > std::numeric_limits<int>::max())
        throw std::runtime_error("Missing embedded texture");
    const std::string_view mime{image.mime_type};
    if (mime != "image/png" && mime != "image/jpeg") throw std::runtime_error("Unsupported texture");
    const auto* bytes = cgltf_buffer_view_data(view);
    if (!bytes) throw std::runtime_error("Empty texture");
    MeshImage pixels(LoadImageFromMemory(mime == "image/png" ? ".png" : ".jpg", bytes,
                                        static_cast<int>(view->size)));
    if (!IsImageValid(pixels.image)) throw std::runtime_error("Could not decode texture");
#ifdef RPC_GPU
    gpu::MeshTexture texture(gpu::uploadTexture(pixels.image, false));
    return textures.emplace(&image, std::move(texture)).first->second.get();
#else
    auto texture = LoadTextureFromImage(pixels.image);
    if (!IsTextureValid(texture)) throw std::runtime_error("Could not upload texture");
    GenTextureMipmaps(&texture);
    SetTextureFilter(texture, TEXTURE_FILTER_TRILINEAR);
    SetTextureWrap(texture, TEXTURE_WRAP_REPEAT);
    textures.emplace(&image, texture);
    return texture;
#endif
}

// Depth and sky-coverage passes need the geometry but never sample its material.
const StaticModel::Level& StaticModel::level(int index) {
    if (!data || index < 0 || static_cast<size_t>(index) >= data->meshes_count)
        throw std::runtime_error("Unknown model LOD");
    auto& [parts, bounds] = levels[index];
    if (!parts.empty()) return levels[index];
    const auto& mesh = data->meshes[index];
    if (!mesh.name || mesh.name != "LOD" + std::to_string(index) || !mesh.primitives_count)
        throw std::runtime_error("Run import_asset.py before placing the model");
    parts.reserve(mesh.primitives_count);
    BoundingBox box{{INFINITY, INFINITY, INFINITY}, {-INFINITY, -INFINITY, -INFINITY}};
    for (size_t i = 0; i < mesh.primitives_count; ++i) {
        const auto& primitive = mesh.primitives[i];
        Part part{};
        if (primitive.material) dress(part, *primitive.material);
        const bool textured = std::ranges::any_of(part.images, [](const auto* image) { return image; });
        part.mesh = upload(primitive, textured, cloth, box);
        parts.push_back(std::move(part));
    }
    // Leave the opaque span contiguous for every batch, including shadow and cover passes.
    std::stable_partition(parts.begin(), parts.end(), [](const Part& part) { return part.tint.a == 255; });
    bounds = Sphere::around(box);
    return levels[index];
}

// A work-in-progress export may still be paired with the previous manifest.
bool StaticModel::matches(int index, int count, int batches, int triangles) const {
    if (!data || index < 0 || index >= count || data->meshes_count != size_t(count)) return false;
    const auto& mesh = data->meshes[index];
    if (mesh.primitives_count != size_t(batches)) return false;
    size_t indices = 0;
    for (size_t i = 0; i < mesh.primitives_count; ++i) {
        const auto* stream = mesh.primitives[i].indices;
        if (!stream) return false;
        indices += stream->count;
    }
    return indices == size_t(triangles) * 3;
}

// Warm at most one new texture per step. A visible colour batch must finish the level immediately.
bool StaticModel::prepare(int index, bool incremental) {
    level(index);
    bool uploaded = false;
    for (auto& part : levels[index].parts) {
        for (size_t kind = 0; kind < mapCount; ++kind) {
            auto& image = part.images[kind];
            if (!image) continue;
            if (incremental && !textures.contains(image)) {
                if (uploaded) return false;
                uploaded = true;
            }
            part.maps[kind] = load(*image);
            image = nullptr;
        }
    }
    return true;
}
} // namespace rpc
