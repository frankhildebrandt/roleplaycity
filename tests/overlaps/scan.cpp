#include "scan.hpp"
#include "graphics/glb.hpp"

#include <raymath.h>

#include <algorithm>
#include <atomic>
#include <cmath>
#include <limits>
#include <map>
#include <numeric>
#include <thread>
#include <tuple>

namespace rpc::overlaps {
unsigned threads = 8;

namespace {
constexpr float endless = std::numeric_limits<float>::infinity();
constexpr std::size_t mostSpots = 8;
constexpr unsigned mostHands = 8;

BoundingBox empty() { return {{endless, endless, endless}, {-endless, -endless, -endless}}; }

void grow(BoundingBox& box, Vector3 p) { box = {Vector3Min(box.min, p), Vector3Max(box.max, p)}; }

BoundingBox around(const std::array<Vector3, 3>& p) {
    auto box = empty();
    for (const auto& corner : p) grow(box, corner);
    return box;
}

bool meet(const BoundingBox& a, const BoundingBox& b) {
    return a.min.x <= b.max.x && a.max.x >= b.min.x && a.min.y <= b.max.y && a.max.y >= b.min.y &&
           a.min.z <= b.max.z && a.max.z >= b.min.z;
}

// Spread the work over the cores in small slices, so a dense corner does not hold up the rest.
template <class Work> void share(std::size_t count, Work work) {
    const auto hands = std::clamp(std::min(threads, std::thread::hardware_concurrency()), 1u, mostHands);
    std::atomic<std::size_t> next{0};
    constexpr std::size_t slice = 64;
    std::vector<std::thread> crew;
    for (unsigned hand = 0; hand < hands; ++hand)
        crew.emplace_back([&, hand] {
            for (std::size_t first; (first = next.fetch_add(slice)) < count;)
                for (auto i = first; i < std::min(first + slice, count); ++i) work(hand, i);
        });
    for (auto& thread : crew) thread.join();
}

// What is left of triangle b inside the prism above triangle a.
std::vector<Vector3> clip(const std::array<Vector3, 3>& a, Vector3 normal, const std::array<Vector3, 3>& b) {
    std::vector<Vector3> piece(b.begin(), b.end()), next;
    for (int edge = 0; edge < 3 && !piece.empty(); ++edge) {
        const auto from = a[edge];
        const auto inward = Vector3CrossProduct(normal, a[(edge + 1) % 3] - from);
        next.clear();
        for (std::size_t i = 0; i < piece.size(); ++i) {
            const auto p = piece[i], q = piece[(i + 1) % piece.size()];
            const float s = Vector3DotProduct(inward, p - from), t = Vector3DotProduct(inward, q - from);
            if (s >= 0) next.push_back(p);
            if ((s < 0) != (t < 0)) next.push_back(Vector3Lerp(p, q, s / (s - t)));
        }
        piece.swap(next);
    }
    return piece;
}

struct Shared {
    float area = 0, gap = 0;
    Vector3 middle{};
};

// The common area of two faces that lie in one plane everywhere within it.
Shared common(const std::array<Vector3, 3>& a, Vector3 normal, const std::array<Vector3, 3>& b, float gap) {
    const auto piece = clip(a, normal, b);
    Shared result;
    if (piece.size() < 3) return result;
    for (const auto& p : piece) {
        result.gap = std::max(result.gap, std::abs(Vector3DotProduct(normal, p - a[0])));
        if (result.gap > gap) return {};
    }
    for (std::size_t i = 2; i < piece.size(); ++i) {
        const float part = 0.5f * std::abs(Vector3DotProduct(
                                      normal, Vector3CrossProduct(piece[i - 1] - piece[0], piece[i] - piece[0])));
        result.middle += (piece[0] + piece[i - 1] + piece[i]) * (part / 3);
        result.area += part;
    }
    if (result.area > 0) result.middle = result.middle * (1 / result.area);
    return result;
}

// The stretch of the line between both planes that lies in this face, and how far the face reaches past the other plane
// on its shorter side.
bool stretch(const std::array<Vector3, 3>& p, Vector3 normal, Vector3 on, Vector3 way, float& from, float& to,
             float& reach) {
    float d[3], low = 0, high = 0;
    for (int i = 0; i < 3; ++i) {
        d[i] = Vector3DotProduct(normal, p[i] - on);
        low = std::min(low, d[i]), high = std::max(high, d[i]);
    }
    reach = std::min(high, -low);
    if (reach <= 0) return false;
    from = endless, to = -endless;
    for (int i = 0; i < 3; ++i) {
        const int j = (i + 1) % 3;
        if ((d[i] < 0) == (d[j] < 0)) continue;
        const float t = Vector3DotProduct(way, Vector3Lerp(p[i], p[j], d[i] / (d[i] - d[j])) - on);
        from = std::min(from, t), to = std::max(to, t);
    }
    return to > from;
}

// Nobody notices two layers of the same paint. Keep a model's own materials apart.
bool alike(Color a, Color b) {
    return a.a == b.a && std::abs(a.r - b.r) + std::abs(a.g - b.g) + std::abs(a.b - b.b) <= 6;
}

void keep(std::vector<Finding::Spot>& spots, const Finding::Spot& spot) {
    spots.push_back(spot);
    std::ranges::sort(spots, [](const auto& a, const auto& b) {
        return std::tie(b.size, a.point.x, a.point.y, a.point.z, a.out.x, a.out.y, a.out.z) <
               std::tie(a.size, b.point.x, b.point.y, b.point.z, b.out.x, b.out.y, b.out.z);
    });
    if (spots.size() > mostSpots) spots.pop_back();
}

void join(Finding& into, const Finding& more) {
    into.size += more.size;
    into.depth = std::max(into.depth, more.depth);
    into.standing = into.standing && more.standing;
    grow(into.box, more.box.min);
    grow(into.box, more.box.max);
    for (const auto& spot : more.spots) keep(into.spots, spot);
}

using Key = std::tuple<Kind, uint32_t, uint32_t, uint32_t, uint32_t>;
Key keyOf(const Finding& f) { return {f.kind, f.meshes[0], f.parts[0], f.meshes[1], f.parts[1]}; }
} // namespace

uint32_t Scene::add(const Shape& mesh, const Place& place) {
    const double c = std::cos(double(place.yaw)) * place.scale, s = std::sin(double(place.yaw)) * place.scale;
    const double dx = place.x - x, dz = place.z - z;
    for (const auto& face : mesh.faces) {
        Solid solid{{}, {}, face.color, meshes, face.part, face.twoSided, place.model};
        for (int i = 0; i < 3; ++i) {
            const auto p = face.corners[i];
            solid.p[i] = {float(dx + p.x * c + p.z * s), float(place.y + double(p.y) * place.scale),
                          float(dz + p.z * c - p.x * s)};
        }
        const auto normal = Vector3CrossProduct(solid.p[1] - solid.p[0], solid.p[2] - solid.p[0]);
        const float length = Vector3Length(normal);
        if (!(length > 1e-8f)) continue;
        solid.normal = normal * (1 / length);
        faces.push_back(solid);
    }
    nodes.clear();
    return meshes++;
}

void Scene::prepare() {
    if (!nodes.empty() || faces.empty()) return;
    order.resize(faces.size());
    std::iota(order.begin(), order.end(), 0u);
    nodes.reserve(2 * faces.size());
    nodes.resize(1);
    build(0, 0, uint32_t(faces.size()));
}

// Children stand side by side. A leaf has a count, a branch the number of its first child.
void Scene::build(uint32_t node, uint32_t first, uint32_t count) {
    auto box = empty(), middles = empty();
    const auto middle = [&](uint32_t i) {
        const auto b = around(faces[i].p);
        return (b.min + b.max) * 0.5f;
    };
    for (auto i = first; i < first + count; ++i) {
        for (const auto& p : faces[order[i]].p) grow(box, p);
        grow(middles, middle(order[i]));
    }
    const auto size = middles.max - middles.min;
    const float widest = std::max({size.x, size.y, size.z});
    if (count <= 4 || widest <= 0) {
        nodes[node] = {box, first, count};
        return;
    }
    const auto axis = widest == size.x ? &Vector3::x : widest == size.y ? &Vector3::y : &Vector3::z;
    const auto half = count / 2;
    std::nth_element(order.begin() + first, order.begin() + first + half, order.begin() + first + count,
                     [&](uint32_t a, uint32_t b) {
                         const float s = middle(a).*axis, t = middle(b).*axis;
                         return s < t || (s == t && a < b);
                     });
    const auto child = uint32_t(nodes.size());
    nodes.resize(child + 2);
    nodes[node] = {box, child, 0};
    build(child, first, half);
    build(child + 1, first + half, count - half);
}

template <class Visit> void Scene::overlapping(const BoundingBox& box, Visit visit) const {
    uint32_t stack[64], depth = 0;
    stack[depth++] = 0;
    while (depth) {
        const auto& node = nodes[stack[--depth]];
        if (!meet(node.box, box)) continue;
        if (!node.count) {
            stack[depth++] = node.first;
            stack[depth++] = node.first + 1;
            continue;
        }
        for (auto i = node.first; i < node.first + node.count; ++i) visit(order[i]);
    }
}

std::vector<Finding> Scene::search(float half, const Settings& settings) {
    prepare();
    if (faces.empty()) return {};
    const float level = std::cos(0.6f * DEG2RAD), steep = std::cos(settings.grazing * DEG2RAD);
    const BoundingBox window{{-half, -endless, -half}, {half, endless, half}};
    const auto within = [&](Vector3 p) { return p.x >= -half && p.x < half && p.z >= -half && p.z < half; };
    std::vector<std::map<Key, Finding>> found(mostHands);

    share(faces.size(), [&](unsigned hand, std::size_t i) {
        const auto& a = faces[i];
        auto box = around(a.p);
        if (!meet(box, window)) return;
        box.min = box.min - Vector3{settings.gap, settings.gap, settings.gap};
        box.max = box.max + Vector3{settings.gap, settings.gap, settings.gap};
        overlapping(box, [&](uint32_t k) {
            if (k <= i) return;
            const auto& b = faces[k];
            if (a.mesh == b.mesh && a.part == b.part) return;
            if (!meet(box, around(b.p))) return;
            const float cosine = Vector3DotProduct(a.normal, b.normal);
            Finding finding{};
            Finding::Spot spot{};
            if (std::abs(cosine) > level) {
                // The back of a one-sided face is never drawn.
                if (cosine < 0 && !a.twoSided && !b.twoSided) return;
                const auto shared = common(a.p, a.normal, b.p, settings.gap);
                if (shared.area <= 1e-6f) return;
                finding.kind = alike(a.color, b.color) ? Kind::twin : Kind::flicker;
                finding.size = shared.area, finding.depth = shared.gap;
                spot = {shared.middle, a.twoSided && !b.twoSided ? b.normal : a.normal, shared.area,
                        a.twoSided && b.twoSided};
            }
            if (finding.size == 0) {
                // The parts of a model are joined by pushing them into each other.
                if (a.mesh == b.mesh && a.model) return;
                const auto line = Vector3CrossProduct(a.normal, b.normal);
                const float sine = Vector3Length(line);
                if (sine < 1e-4f) return;
                const auto way = line * (1 / sine);
                // A point on both planes near this face keeps the sums small.
                const float offset = Vector3DotProduct(b.normal, b.p[0] - a.p[0]);
                const auto on = a.p[0] + (b.normal - a.normal * cosine) * (offset / (sine * sine));
                float a0, a1, b0, b1, ra, rb;
                if (!stretch(a.p, b.normal, on, way, a0, a1, ra) || !stretch(b.p, a.normal, on, way, b0, b1, rb)) return;
                const float from = std::max(a0, b0), to = std::min(a1, b1), reach = std::min(ra, rb);
                if (to - from < 0.001f || reach < settings.touch) return;
                finding.kind = std::abs(cosine) > steep ? Kind::graze : Kind::pierce;
                finding.size = to - from, finding.depth = reach;
                finding.standing = std::max(a.normal.y, b.normal.y) > 0.85f;
                spot = {on + way * (0.5f * (from + to)), Vector3Normalize(a.normal + b.normal), to - from,
                        a.twoSided || b.twoSided};
            }
            if (!within(spot.point)) return;
            const bool swap = std::tie(b.mesh, b.part) < std::tie(a.mesh, a.part);
            const auto &first = swap ? b : a, &second = swap ? a : b;
            finding.meshes[0] = first.mesh, finding.meshes[1] = second.mesh;
            finding.parts[0] = first.part, finding.parts[1] = second.part;
            finding.colors[0] = first.color, finding.colors[1] = second.color;
            finding.box = {spot.point, spot.point};
            finding.spots = {spot};
            const auto [place, fresh] = found[hand].try_emplace(keyOf(finding), finding);
            if (!fresh) join(place->second, finding);
        });
    });
    for (std::size_t hand = 1; hand < found.size(); ++hand)
        for (auto& [key, finding] : found[hand]) {
            const auto [place, fresh] = found[0].try_emplace(key, finding);
            if (!fresh) join(place->second, finding);
        }
    std::vector<Finding> result;
    for (auto& [key, finding] : found[0]) result.push_back(std::move(finding));
    return result;
}

Scene::Hit Scene::cast(Vector3 from, Vector3 way, float reach, bool any) const {
    Hit hit{reach, UINT32_MAX};
    const Vector3 inverse{1 / way.x, 1 / way.y, 1 / way.z};
    const auto enters = [&](const BoundingBox& box) {
        float low = 0, high = hit.distance;
        for (const auto axis : {&Vector3::x, &Vector3::y, &Vector3::z}) {
            const float s = (box.min.*axis - from.*axis) * inverse.*axis, t = (box.max.*axis - from.*axis) * inverse.*axis;
            low = std::fmax(low, std::fmin(s, t)), high = std::fmin(high, std::fmax(s, t));
        }
        return low <= high * 1.00001f ? low : endless;
    };
    uint32_t stack[64], depth = 0;
    stack[depth++] = 0;
    while (depth) {
        const auto& node = nodes[stack[--depth]];
        if (enters(node.box) == endless) continue;
        if (!node.count) {
            const bool flip = enters(nodes[node.first].box) < enters(nodes[node.first + 1].box);
            stack[depth++] = node.first + flip;
            stack[depth++] = node.first + !flip;
            continue;
        }
        for (auto i = node.first; i < node.first + node.count; ++i) {
            const auto& face = faces[order[i]];
            const auto u = face.p[1] - face.p[0], v = face.p[2] - face.p[0];
            const auto h = Vector3CrossProduct(way, v);
            const float det = Vector3DotProduct(u, h);
            if (std::abs(det) < 1e-12f || (det < 0 && !face.twoSided)) continue;
            const auto s = from - face.p[0];
            const float a = Vector3DotProduct(s, h) / det;
            if (a < 0 || a > 1) continue;
            const auto q = Vector3CrossProduct(s, u);
            const float b = Vector3DotProduct(way, q) / det, t = Vector3DotProduct(v, q) / det;
            if (b < 0 || a + b > 1 || t <= 1e-4f || t >= hit.distance) continue;
            hit = {t, order[i]};
            if (any) return hit;
        }
    }
    return hit;
}

void Scene::look(std::vector<Finding>& findings, const std::vector<Vector3>& eyes, float reach) {
    prepare();
    constexpr int tries = 24;
    constexpr float lift = 0.004f;
    share(findings.size(), [&](unsigned, std::size_t n) {
        auto& finding = findings[n];
        for (const auto& spot : finding.spots) {
            std::vector<std::pair<float, std::size_t>> close;
            for (std::size_t i = 0; i < eyes.size(); ++i) {
                const auto to = eyes[i] - spot.point;
                const float distance = Vector3Length(to), facing = Vector3DotProduct(to, spot.out) / distance;
                if (distance > reach || distance < 0.3f || (facing < 0.05f && !(spot.bothSides && facing < -0.05f)))
                    continue;
                // Prefer a few steps back with a view from the front.
                close.emplace_back(std::max(distance, 1.5f) / std::sqrt(std::abs(facing)), i);
            }
            const auto most = std::min<std::size_t>(close.size(), tries);
            std::ranges::partial_sort(close, close.begin() + std::ptrdiff_t(most));
            for (std::size_t i = 0; i < most; ++i) {
                const auto eye = eyes[close[i].second];
                const float side = Vector3DotProduct(eye - spot.point, spot.out) < 0 ? -1.0f : 1.0f;
                const auto target = spot.point + spot.out * (side * lift), way = target - eye;
                const float distance = Vector3Length(way);
                if (cast(eye, way * (1 / distance), distance - 0.001f, true).face != UINT32_MAX) continue;
                // The share of the view that the piece fills, in millionths of the sphere around the eye.
                const float width = finding.kind == Kind::flicker || finding.kind == Kind::twin
                                        ? spot.size
                                        : spot.size * std::min(finding.depth, 0.05f);
                const float share = 1e6f * width / (4 * PI * distance * distance);
                if (share > finding.share) finding.share = share, finding.eye = eye, finding.point = spot.point;
                finding.seen = true;
                break;
            }
        }
    });
}

Image Scene::picture(const Finding& finding, Vector3 eye, Vector3 point, int width, int height) {
    prepare();
    const float distance = Vector3Distance(eye, point);
    const auto extent = finding.box.max - finding.box.min;
    const float size = std::clamp(Vector3Length(extent), 0.5f, distance);
    // Come closer with a longer lens instead of moving the eye through a wall.
    const float zoom = std::clamp(0.9f * size / distance, 0.06f, 0.8f);
    const auto ahead = Vector3Normalize(point - eye);
    const auto right = Vector3Normalize(Vector3CrossProduct(ahead, std::abs(ahead.y) > 0.99f ? Vector3{1, 0, 0} : Vector3{0, 1, 0}));
    const auto up = Vector3CrossProduct(right, ahead);
    const auto sun = Vector3Normalize({-0.5f, 0.8f, 0.45f});
    auto image = GenImageColor(width, height, SKYBLUE);
    auto* pixels = static_cast<Color*>(image.data);
    share(std::size_t(height), [&](unsigned, std::size_t row) {
        for (int column = 0; column < width; ++column) {
            const float u = (2 * (float(column) + 0.5f) / float(width) - 1) * zoom;
            const float v = (1 - 2 * (float(row) + 0.5f) / float(height)) * zoom * float(height) / float(width);
            const auto hit = cast(eye, Vector3Normalize(ahead + right * u + up * v), 90, false);
            if (hit.face == UINT32_MAX) continue;
            const auto& face = faces[hit.face];
            const float light = 0.62f + 0.38f * std::max(0.0f, std::abs(Vector3DotProduct(face.normal, sun)));
            Vector3 paint{float(face.color.r), float(face.color.g), float(face.color.b)};
            for (int i = 0; i < 2; ++i)
                if (face.mesh == finding.meshes[i] && face.part == finding.parts[i])
                    paint = Vector3Lerp(paint, i ? Vector3{40, 120, 255} : Vector3{255, 120, 20}, 0.6f);
            paint = paint * light;
            pixels[int(row) * width + column] = {static_cast<unsigned char>(paint.x), static_cast<unsigned char>(paint.y),
                                                 static_cast<unsigned char>(paint.z), 255};
        }
    });
    for (int radius = height / 9; radius < height / 9 + 3; ++radius)
        ImageDrawCircleLines(&image, width / 2, height / 2, radius, RED);
    return image;
}

Shape loadModel(const std::string& path) {
    const auto data = loadGlb(path);
    Shape mesh;
    if (!data->meshes_count) return mesh;
    const auto& level = data->meshes[0];
    for (std::size_t n = 0; n < level.primitives_count; ++n) {
        const auto& part = level.primitives[n];
        const auto* material = part.material;
        if (material && material->alpha_mode == cgltf_alpha_mode_blend) continue;
        const auto* base = cgltf_find_accessor(&part, cgltf_attribute_type_position, 0);
        if (!base || !part.indices) throw std::runtime_error("Invalid model " + path);
        const auto points = unpack(base, base->count, cgltf_type_vec3);
        Color color = WHITE;
        bool textured = false;
        if (material) {
            const auto& pbr = material->pbr_metallic_roughness;
            const auto channel = [&](int i) {
                return static_cast<unsigned char>(255 * std::pow(std::clamp(pbr.base_color_factor[i], 0.0f, 1.0f), 1 / 2.2f));
            };
            color = {channel(0), channel(1), channel(2), 255};
            textured = pbr.base_color_texture.texture;
        }
        // A picture never matches a plain colour. Two parts with pictures count as different ones.
        if (textured) color.a = static_cast<unsigned char>(n % 200);
        const auto corner = [&](std::size_t i) {
            const auto k = cgltf_accessor_read_index(part.indices, i);
            if (k >= base->count) throw std::runtime_error("Invalid index in " + path);
            return Vector3{points[3 * k], points[3 * k + 1], points[3 * k + 2]};
        };
        for (std::size_t i = 0; i + 2 < part.indices->count; i += 3)
            mesh.faces.push_back({{corner(i), corner(i + 1), corner(i + 2)}, color, mesh.parts, material && material->double_sided});
        ++mesh.parts;
    }
    return mesh;
}
} // namespace rpc::overlaps
