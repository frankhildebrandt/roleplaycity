#include "geometry.hpp"
#include "crumple.hpp"
#include "head_field.hpp"
#include "smooth.hpp"
#include "color.hpp"
#include "modules.hpp"
#include "world/digest.hpp"
#include "world/journal.hpp"
#include "world/shared.hpp"
#ifdef RPC_GPU
#include "layers.hpp"
#endif

#include <raymath.h>
#include <sol/sol.hpp>

#include <algorithm>
#include <array>
#include <cmath>
#include <limits>
#include <stdexcept>

namespace rpc {
Geometry::Geometry() : journal(noting ? std::make_unique<world::Journal>() : nullptr) {}

Geometry::~Geometry() {
    release();
}

void Geometry::release() {
#ifdef RPC_GPU
    buffer = {};
#else
    if (gpu.vboId) UnloadMesh(gpu);
    gpu = {};
#endif
}

void Geometry::vertex(Vector3 point, Vector3 normal, Color color) {
    vertices.push_back(point);
    normals.push_back(normal);
    colors.push_back(color);
}

// Project the current building in metres. Windows, plants and ground keep their UVs.
void Geometry::wallUV(std::size_t first, float x, float y, float z, float w, float d) {
    if (first > vertices.size()) throw std::invalid_argument("Invalid wall range");
    for (auto i = first; i < vertices.size(); ++i) {
        if (colors[i].a < 0x36 || colors[i].a > 0x3c) continue;
        if (uv.size() < vertices.size()) {
            uv.resize(vertices.size());
            secondary.resize(vertices.size());
        }
        const bool side = std::abs(normals[i].x) > std::abs(normals[i].z);
        uv[i] = {side ? vertices[i].z - z : vertices[i].x - x, vertices[i].y - y};
        secondary[i] = {0.5f * (side ? d : w), 0.0f};
    }
}

void Geometry::joint(Vector3 center, float width, float depth, float darkness, float yaw) {
    if (width <= 0 || depth <= 0) throw std::invalid_argument("A joint needs a length and a width");
    const float turn = (yaw + (width > depth ? 0.0f : 90.0f)) * DEG2RAD;
    const Vector3 along{std::cos(turn), 0, -std::sin(turn)}, across{-along.z, 0, along.x};
    const float half = 0.5f * std::max(width, depth), thin = 0.5f * std::min(width, depth);
    const auto shade = static_cast<unsigned char>(255 * std::clamp(darkness, 0.0f, 1.0f));
    uv.resize(vertices.size());
    secondary.resize(vertices.size());
    for (const Vector2 corner : {Vector2{-1, 1}, {1, 1}, {1, -1}, {-1, 1}, {1, -1}, {-1, -1}}) {
        vertex(center + along * (corner.x * half), across, Color{shade, shade, shade, 0x3e});
        uv.push_back({corner.y, 0});
        secondary.push_back({thin, -5});
    }
}

void Geometry::windscreen(Vector3 pivot, float lean, float spacing, float reach) {
    const Vector3 up{0, std::cos(lean), std::sin(lean)}, outward{0, up.z, -up.y};
    uv.resize(vertices.size());
    secondary.resize(vertices.size());
    for (std::size_t i = 0; i < vertices.size(); ++i) {
        const auto from = vertices[i] - pivot;
        if (colors[i].a != 0x3e || std::abs(Vector3DotProduct(from, outward)) > 0.002f) continue;
        uv[i] = {from.x, Vector3DotProduct(from, up)};
        secondary[i] = {spacing, reach};
    }
}

void Geometry::smooth(float degrees, std::size_t from) {
    if (gridIndices.indexed()) throw std::invalid_argument("Smooth requires a triangle list");
    smooth::apply(vertices, normals, colors, degrees, from);
}

// Cut a triangle through the middle of one edge. The second half goes to the end of the list.
void Geometry::halve(std::size_t triangle, int edge) {
    const auto a = triangle + edge, b = triangle + (edge + 1) % 3, first = vertices.size();
    const auto split = [&](auto& list, auto middle) {
        for (std::size_t k = 0; k < 3; ++k) list.push_back(list[triangle + k]);
        const auto value = middle(list[a], list[b]);
        list[b] = value;
        list[first + edge] = value;
    };
    split(vertices, [](Vector3 u, Vector3 v) { return (u + v) * 0.5f; });
    split(normals, [](Vector3 u, Vector3 v) { return Vector3Normalize(u + v); });
    split(colors, [](Color u, Color) { return u; });
    if (uv.empty()) return;
    split(uv, [](Vector2 u, Vector2 v) { return (u + v) * 0.5f; });
    split(secondary, [](Vector2 u, Vector2 v) { return (u + v) * 0.5f; });
}

void Geometry::crumple(Vector3 center, Vector3 radius, Vector3 push) {
    if (gridIndices.indexed()) throw std::invalid_argument("Crumple requires a triangle list");
    if (radius.x <= 0 || radius.y <= 0 || radius.z <= 0) throw std::invalid_argument("Invalid dent");
    const crumple::Dent dent{center, radius, push};
    if (!uv.empty()) {
        uv.resize(vertices.size());
        secondary.resize(vertices.size());
    }
    for (std::size_t t = 0; t < vertices.size(); t += 3)
        for (int edge = 0, cuts = 0; cuts < 12 && (edge = crumple::stiff(dent, &vertices[t])) < 3; ++cuts)
            halve(t, edge);
    for (std::size_t t = 0; t < vertices.size(); t += 3) {
        bool moved = false;
        for (auto i = t; i < t + 3; ++i) {
            const auto place = crumple::bend(dent, vertices[i]);
            moved = moved || Vector3DistanceSqr(place, vertices[i]) > 4e-6f;
            vertices[i] = place;
        }
        const auto facing = Vector3CrossProduct(vertices[t + 1] - vertices[t], vertices[t + 2] - vertices[t]);
        if (!moved || Vector3LengthSqr(facing) < 1e-14f) continue;
        for (auto i = t; i < t + 3; ++i) normals[i] = Vector3Normalize(facing);
    }
}

void Geometry::add(const cut::Piece& piece) {
    for (std::size_t i = 2; i < piece.corners.size(); ++i)
        for (const auto k : {std::size_t{0}, i - 1, i}) {
            const auto& corner = piece.corners[k];
            vertex(corner.point, corner.normal, corner.color);
            uv.push_back(corner.uv);
            secondary.push_back(corner.secondary);
        }
}

// Only the painted skin gets a rim, panes and the lining inside do not.
void Geometry::rim(const cut::Piece& piece, const cut::Shape& shape) {
    const auto count = piece.corners.size();
    for (std::size_t i = 0; i < count; ++i) {
        const auto &a = piece.corners[i], &b = piece.corners[(i + 1) % count];
        if (!shape.rimmed(piece.seams[i]) || a.color.a != 0x3d || a.normal.x * shape.side < 0.3f) continue;
        const auto c = shape.behind(b.point), d = shape.behind(a.point);
        const auto facing = Vector3Normalize(Vector3CrossProduct(b.point - a.point, c - a.point));
        for (const float way : {1.0f, -1.0f}) {
            const auto wall = [&](Vector3 p) { return cut::Corner{p, facing * way, a.color, {}, {}}; };
            cut::Piece strip{{wall(a.point), wall(b.point), wall(c), wall(d)}, {}};
            if (way < 0) std::reverse(strip.corners.begin(), strip.corners.end());
            add(strip);
        }
    }
}

// Close the gaps in front of a triangle that stays as it is.
void Geometry::keep(std::size_t from, std::size_t to) {
    if (from == to) return;
    const auto shift = [&](auto& list) { std::copy_n(list.begin() + from, 3, list.begin() + to); };
    shift(vertices);
    shift(normals);
    shift(colors);
    shift(uv);
    shift(secondary);
}

void Geometry::cut(Geometry& part, const cut::Shape& shape) {
    if (gridIndices.indexed()) throw std::invalid_argument("A cut requires a triangle list");
    for (auto* g : {this, &part}) {
        g->uv.resize(g->vertices.size());
        g->secondary.resize(g->vertices.size());
    }
    Geometry rest;
    std::size_t kept = 0;
    for (std::size_t t = 0; t < vertices.size(); t += 3) {
        if (shape.misses(&vertices[t])) {
            keep(t, kept);
            kept += 3;
            continue;
        }
        cut::Piece piece;
        for (auto i = t; i < t + 3; ++i) {
            piece.corners.push_back({vertices[i], normals[i], colors[i], uv[i], secondary[i]});
            piece.seams.push_back(cut::none);
        }
        std::vector<cut::Piece> outside;
        for (std::size_t side = 0; side <= shape.sides() && !piece.corners.empty(); ++side)
            outside.push_back(cut::split(piece, shape, side));
        if (piece.corners.size() < 3) {
            keep(t, kept);
            kept += 3;
            continue;
        }
        for (const auto& scrap : outside) rest.add(scrap);
        rest.rim(piece, shape);
        part.add(piece);
        part.rim(piece, shape);
    }
    const auto join = [&](auto& list, const auto& more) {
        list.resize(kept);
        list.insert(list.end(), more.begin(), more.end());
    };
    join(vertices, rest.vertices);
    join(normals, rest.normals);
    join(colors, rest.colors);
    join(uv, rest.uv);
    join(secondary, rest.secondary);
}

Geometry::TriangleColors::TriangleColors(uint32_t rgb) : first(color(rgb)), second(first), third(first) {}

// Only RGB can vary. The renderer assigns a whole triangle to the layer of its first corner.
Geometry::TriangleColors::TriangleColors(uint32_t a, uint32_t b, uint32_t c)
    : TriangleColors(color(a), color(b), color(c)) {}

Geometry::TriangleColors::TriangleColors(Color a, Color b, Color c) : first(a), second(b), third(c) {
    if (first.a != second.a || first.a != third.a)
        throw std::invalid_argument("Triangle corners must share one material");
}

void Geometry::triangle(Vector3 a, Vector3 b, Vector3 c, uint32_t rgb) {
    triangle(a, b, c, TriangleColors(rgb));
}

void Geometry::triangle(Vector3 a, Vector3 b, Vector3 c, const TriangleColors& paint) {
    const auto normal = Vector3Normalize(Vector3CrossProduct(b - a, c - a));
    vertex(a, normal, paint.first);
    vertex(b, normal, paint.second);
    vertex(c, normal, paint.third);
}

void Geometry::stamp(const Geometry& source, double x, double y, double z, double yaw,
                     std::span<const Color> palette, std::size_t first, std::size_t end) {
    if (&source == this || source.gridIndices.indexed() || !source.uv.empty() ||
        first > end || end > source.triangles())
        throw std::invalid_argument("Expected a separate, untextured triangle list and a valid range");
    constexpr double limit = std::numeric_limits<float>::max();
    if (!(std::abs(x) <= limit && std::abs(y) <= limit && std::abs(z) <= limit && std::isfinite(yaw)))
        throw std::invalid_argument("Invalid stamp transform");

    // Validate the entire range before appending anything. A gradient still belongs to just one layer.
    const auto material = [&](Color slot) {
        if (slot.a != 255 || slot.r || slot.g || !slot.b || slot.b > palette.size())
            throw std::invalid_argument("Invalid stamp palette slot");
        return palette[slot.b - 1].a;
    };
    for (auto i = 3 * first; i < 3 * end; i += 3) {
        const auto tag = material(source.colors[i]);
        if (material(source.colors[i + 1]) != tag || material(source.colors[i + 2]) != tag)
            throw std::invalid_argument("Triangle corners must share one material");
    }

    // Keep the placement in Lua's precision until the final conversion to staging vertices.
    const double c = std::cos(yaw), s = std::sin(yaw);
    const auto turn = [=](Vector3 p, double dx, double dy, double dz) {
        return Vector3{float(dx + p.x * c + p.z * s), float(dy + p.y), float(dz + p.z * c - p.x * s)};
    };
    auto out = vertices.size();
    const auto count = out + 3 * (end - first);
    vertices.resize(count);
    normals.resize(count);
    colors.resize(count);
    for (auto i = 3 * first; i < 3 * end; ++i, ++out) {
        vertices[out] = turn(source.vertices[i], x, y, z);
        normals[out] = turn(source.normals[i], 0, 0, 0);
        colors[out] = palette[source.colors[i].b - 1];
    }
}

void Geometry::quad(Vector3 a, Vector3 b, Vector3 c, Vector3 d, uint32_t rgb) {
    triangle(a, b, c, rgb);
    triangle(a, c, d, rgb);
}

// Convert a row-major grid to triangles split along the NE/SW diagonal.
void Geometry::grid(float x, float z, float step, int side, const std::vector<Sample>& samples,
                    bool textured, bool skirt) {
#ifdef RPC_GPU
    gridIndices.add(vertices.size(), side);
    const auto count = vertices.size() + GridIndices::padded(side);
#else
    const auto count = vertices.size() + 6 * (side - 1) * (side - 1);
#endif
    const auto total = count + (skirt ? 24 * (side - 1) : 0);
    vertices.reserve(total);
    normals.reserve(total);
    colors.reserve(total);
    if (textured) {
        uv.reserve(total);
        secondary.reserve(total);
        uv.resize(vertices.size());
        secondary.resize(vertices.size());
    }
    auto point = [&](int i) -> Vector3 {
        return {x + (i % side) * step, samples[i].height, z + (i / side) * step};
    };
    // Neighbouring samples give a smooth slope. The border has to make do with one side.
    auto slope = [&](int i) {
        const int col = i % side, row = i / side;
        const int left = col ? i - 1 : i, right = col < side - 1 ? i + 1 : i;
        const int back = row ? i - side : i, front = row < side - 1 ? i + side : i;
        return Vector3Normalize({(samples[left].height - samples[right].height) / ((right - left) * step), 1,
                                 (samples[back].height - samples[front].height) / ((front - back) / side * step)});
    };
    auto emit = [&](int i) {
        vertex(point(i), slope(i), samples[i].color);
        if (textured) {
            uv.push_back(samples[i].uv);
            secondary.push_back(samples[i].secondary);
        }
    };
#ifdef RPC_GPU
    for (int i = 0; i < side * side; ++i)
        emit(i);
    while (vertices.size() < count)
        emit(side * side - 1);
#else
    for (int row = 0; row < side - 1; ++row) {
        for (int col = 0; col < side - 1; ++col) {
            const int a = row * side + col;
            for (int i : {a, a + side, a + 1, a + 1, a + side, a + side + 1})
                emit(i);
        }
    }
#endif
    if (!skirt) return;
    // A vertical face hides the seam between patches of different resolutions. Keep the four edges wound outward.
    auto edge = [&](int from, int to) {
        const auto a = point(from), b = point(to);
        const auto tint = samples[from].color;
        const float y = std::min(a.y, b.y) - step;
        quad(a, b, {b.x, y, b.z}, {a.x, y, a.z}, (tint.r << 16) | (tint.g << 8) | tint.b);
    };
    for (int i = 0; i < side - 1; ++i) {
        edge(i, i + 1);
        edge(side * (i + 1) - 1, side * (i + 2) - 1);
        edge(side * side - 1 - i, side * side - 2 - i);
        edge(side * (i + 1), side * i);
    }
}

void Geometry::box(Vector3 center, Vector3 size, uint32_t rgb, Vector3 rotation) {
    const auto transform = MatrixRotateXYZ(rotation);
    const auto x = Vector3Transform({size.x / 2, 0, 0}, transform);
    const auto y = Vector3Transform({0, size.y / 2, 0}, transform);
    const auto z = Vector3Transform({0, 0, size.z / 2}, transform);
    auto face = [&](Vector3 n, Vector3 u, Vector3 v) {
        const auto p = center + n;
        quad(p - u - v, p + u - v, p + u + v, p - u + v, rgb);
    };
    face(x, y, z);
    face(Vector3Negate(x), z, y);
    face(y, z, x);
    face(Vector3Negate(y), x, z);
    face(z, x, y);
    face(Vector3Negate(z), y, x);
}

// Tubes with few sides are posts with edges, all others are round.
void Geometry::tube(Vector3 from, Vector3 to, float base, float tip, int sides, uint32_t rgb) {
    sides = std::clamp(sides, 3, 64);
    const auto axis = Vector3Normalize(to - from);
    const auto u = Vector3Normalize(Vector3Perpendicular(axis));
    const auto v = Vector3CrossProduct(axis, u);
    const auto tilt = axis * ((base - tip) / Vector3Distance(from, to));
    auto wall = [&](Vector3 a, Vector3 b, Vector3 c, Vector3 na, Vector3 nb, Vector3 nc) {
        if (sides < 6) return triangle(a, b, c, rgb);
        vertex(a, Vector3Normalize(na + tilt), color(rgb));
        vertex(b, Vector3Normalize(nb + tilt), color(rgb));
        vertex(c, Vector3Normalize(nc + tilt), color(rgb));
    };
    auto previous = u;
    for (int i = 1; i <= sides; ++i) {
        const auto angle = 2 * PI * i / sides;
        const auto next = u * std::cos(angle) + v * std::sin(angle);
        const auto a = from + previous * base;
        const auto b = from + next * base;
        const auto c = to + next * tip;
        const auto d = to + previous * tip;
        if (base > 0) {
            triangle(from, b, a, rgb);
            wall(a, b, c, previous, next, next);
        }
        if (tip > 0) {
            triangle(to, d, c, rgb);
            wall(a, c, d, previous, next, previous);
        }
        previous = next;
    }
}

void Geometry::oval(Vector3 center, Vector3 radius, int sides, uint32_t rgb) {
    sides = std::clamp(sides, 4, 32);
    const int bands = sides / 2;
    auto emit = [&](int ring, int i) {
        const float u = 2 * PI * i / sides;
        const float v = PI * (static_cast<float>(ring) / bands - 0.5f);
        const Vector3 unit{std::cos(v) * std::cos(u), std::sin(v), std::cos(v) * std::sin(u)};
        vertex(center + unit * radius, Vector3Normalize(unit / radius), color(rgb));
    };
    for (int ring = 0; ring < bands; ++ring) {
        for (int i = 0; i < sides; ++i) {
            if (ring < bands - 1) {
                emit(ring, i);
                emit(ring + 1, i);
                emit(ring + 1, i + 1);
            }
            if (ring > 0) {
                emit(ring, i);
                emit(ring + 1, i + 1);
                emit(ring, i + 1);
            }
        }
    }
}

// The vertex shader expands these three corners around a shared world-space anchor.
void Geometry::particle(float x, float y, float z, float phase, float seed) {
    for (Vector2 corner : {Vector2{-1, 0}, Vector2{1, 0}, Vector2{0, 1}}) {
        vertices.push_back({x, y, z});
        normals.push_back({0, 1, 0});
        colors.push_back(WHITE);
        uv.push_back(corner);
        secondary.push_back({phase, seed});
    }
}

// The normal carries the speed at the nozzle and the colour the look of the drop.
void Geometry::drop(Vector3 place, Vector3 speed, float phase, float life, Color look) {
    for (Vector2 corner : {Vector2{-1, 0}, Vector2{1, 0}, Vector2{0, 1}}) {
        vertex(place, speed, look);
        uv.push_back(corner);
        secondary.push_back({phase, -life});
    }
}

// A strip of running water. It lies between two points of the curb and as far beside them. The way counts the metres to
// the drain at both ends and the share how much of the strip the water fills there, see shaders/runoff.glsl.
void Geometry::stream(Vector3 from, Vector3 to, Vector2 across, Vector2 way, Vector2 share) {
    const auto corner = [&](Vector3 place, float metres, float fill, float side) {
        vertex({place.x + across.x * side, place.y, place.z + across.y * side}, {0, 1, 0},
               ColorFromNormalized({std::clamp(fill, 0.0f, 1.0f), 0, 0, 1}));
        uv.push_back({metres, side});
        secondary.push_back({0, -60});
    };
    const auto start = [&](float side) { corner(from, way.x, share.x, side); };
    const auto end = [&](float side) { corner(to, way.y, share.y, side); };
    start(0), start(1), end(1);
    start(0), end(1), end(0);
}

// Store a mark for every vertex from the first one on. The longest free piece widens the bounds.
template <class Mark> void Geometry::hang(std::size_t first, Mark mark) {
    if (first >= vertices.size()) throw std::invalid_argument("No cloth to hang");
    uv.resize(vertices.size());
    secondary.resize(vertices.size());
    for (auto i = first; i < vertices.size(); ++i) {
        secondary[i] = mark(vertices[i]);
        sway = std::max(sway, secondary[i].x);
    }
}

// Everything since the first vertex flies from the pole at this place.
void Geometry::flag(std::size_t first, float x, float z) {
    Vector2 middle{};
    for (auto i = first; i < vertices.size(); ++i) middle += Vector2{vertices[i].x - x, vertices[i].z - z};
    const float heading = std::atan2(middle.y, middle.x);
    const Vector2 along{std::cos(heading), std::sin(heading)};
    hang(first, [&](Vector3 point) {
        return Cloth::mark(Cloth::flag, (point.x - x) * along.x + (point.z - z) * along.y, heading);
    });
}

// Everything since the first vertex hangs from this height.
void Geometry::hem(std::size_t first, float top, float heading, Cloth::Kind kind) {
    hang(first, [&](Vector3 point) { return Cloth::mark(kind, top - point.y, heading); });
}

void Geometry::follow(const HeadField& field, Vector3 seat, float pitch) {
    const float c = std::cos(pitch), s = std::sin(pitch);
    struct {
        const HeadField& field;
        Offset seat;
        float c, s;

        Offset at(const Offset& p) const {
            const auto move = field.at(seat + Offset{p.x, c * p.y - s * p.z, s * p.y + c * p.z});
            return {move.x, c * move.y + s * move.z, c * move.z - s * move.y};
        }
    } const local{field, {seat.x, seat.y, seat.z}, c, s};
    std::vector<float> points, directions;
    for (std::size_t i = 0; i < vertices.size(); ++i) {
        points.insert(points.end(), {vertices[i].x, vertices[i].y, vertices[i].z});
        directions.insert(directions.end(), {normals[i].x, normals[i].y, normals[i].z});
    }
    fitField(points, directions, local);
    for (std::size_t i = 0; i < vertices.size(); ++i) {
        vertices[i] = {points[3 * i], points[3 * i + 1], points[3 * i + 2]};
        normals[i] = {directions[3 * i], directions[3 * i + 1], directions[3 * i + 2]};
    }
}

void Geometry::prepare() {
    if (vertices.empty()) return;
    BoundingBox box{vertices.front(), vertices.front()};
    for (const auto& point : vertices)
        box = {Vector3Min(box.min, point), Vector3Max(box.max, point)};
    sphere = Sphere::around(box);
    sphere.radius += sway;
    if (!uv.empty()) {
        uv.resize(vertices.size());
        secondary.resize(vertices.size());
    }
#ifdef RPC_GPU
    prepared = std::make_unique<Prepared>();
    prepared->order = gridIndices.finish(vertices.size());
    prepared->sizes = arrange(prepared->order, colors, secondary, sway > 0);
    prepared->windows = litWindows(vertices, normals, colors);
#endif
}

uint64_t Geometry::fingerprint() {
#ifdef RPC_GPU
    if (!prepared) prepare();
#else
    prepare();
#endif
    world::Digest result;
    const auto add = [&](const auto& values) { result.add(std::as_bytes(std::span(values))); };
    add(vertices);
    add(normals);
    add(colors);
    add(uv);
    add(secondary);
#ifdef RPC_GPU
    if (prepared) {
        add(prepared->order);
        add(prepared->sizes);
    }
#endif
    return result.value();
}

void Geometry::clear() {
    sway = 0;
    std::vector<Vector3>().swap(vertices);
    std::vector<Vector3>().swap(normals);
    std::vector<Color>().swap(colors);
    std::vector<Vector2>().swap(uv);
    std::vector<Vector2>().swap(secondary);
}

// Both backends copy the staging arrays before returning. The notes for the baked world are all it needs. Without a
// window the vertices stay where they are, so tests can look at them.
void Geometry::upload() {
    if (journal) return clear();
    if (vertices.empty()) return;
    release();
#ifdef RPC_GPU
    if (!rpc::gpu::device()) return;
    if (!prepared) prepare();
    Mesh gpu{};
#else
    prepare();
#endif
    gpu.vertexCount = static_cast<int>(vertices.size());
    gpu.vertices = &vertices.front().x;
    gpu.normals = &normals.front().x;
    gpu.colors = &colors.front().r;
    if (!uv.empty()) {
        gpu.texcoords = &uv.front().x;
        gpu.texcoords2 = &secondary.front().x;
    }
#ifdef RPC_GPU
    buffer = rpc::gpu::MeshBuffer(gpu, {}, {}, prepared->order);
    buffer.divide(prepared->sizes);
    buffer.windows = std::move(prepared->windows);
    prepared.reset();
#else
    gpu.triangleCount = static_cast<int>(triangles());
    UploadMesh(&gpu, false);
    gpu.vertices = nullptr;
    gpu.normals = nullptr;
    gpu.colors = nullptr;
    gpu.texcoords = gpu.texcoords2 = nullptr;
#endif
    clear();
}

// Shares between zero and one, packed the way shaders/drops.glsl reads them.
static Color look(float size, float spread, float ring, float cover) {
    return ColorFromNormalized({std::clamp(size, 0.0f, 1.0f), std::clamp(spread, 0.0f, 1.0f), ring, cover});
}

// Baked geometry can only repeat calls whose arguments are plain numbers.
static void unrepeatable(const Geometry& g) {
    if (g.journal) throw std::logic_error("This geometry cannot be baked");
}

// Validate before narrowing so an out-of-range value cannot wrap into a different material.
static uint32_t cornerColor(double value) {
    if (!(value >= 0 && value <= UINT32_MAX && value == std::trunc(value)))
        throw std::invalid_argument("Invalid triangle color");
    return static_cast<uint32_t>(value);
}

void bindGeometry(sol::state& lua) {
    auto shape = lua.new_usertype<Geometry>("Geometry", sol::constructors<Geometry()>());
    const auto repeatable = [&](const char* name, auto function) {
        shape.set_function(name, world::noted(name, function));
    };
    Geometry::clearPlants();
    repeatable("plant", [](Geometry& g, float x, float y, float z, float height, float flex,
                                    sol::optional<int> key, sol::optional<float> yaw) {
        if (g.journal && key.value_or(0)) g.journal->plants.insert(*key);
        return g.plant({x, y, z}, height, flex, key.value_or(0), yaw.value_or(0));
    });
    repeatable("still", world::method<&Geometry::still>);
    repeatable("flag", world::method<&Geometry::flag>);
    repeatable("hem", [](Geometry& g, std::size_t first, float top, float heading) {
        g.hem(first, top, heading);
    });
    repeatable("sheet", [](Geometry& g, std::size_t first, float top, float heading) {
        g.hem(first, top, heading, Cloth::sheet);
    });
    repeatable("card", [](Geometry& g, float x, float y, float z, float height, float yaw, int layer, float reach,
                                  float middle) { g.card({x, y, z}, height, yaw, layer, reach, middle); });
    repeatable("grass", world::method<&Geometry::grass>);
    repeatable("fern", world::method<&Geometry::fern>);
    shape.set_function("clearPlants", &Geometry::clearPlants);
    shape.set_function("planted", &Geometry::planted);
    shape.set_function("triangles", &Geometry::triangles);
    shape.set_function("fingerprint", [](Geometry& g) { return std::to_string(g.fingerprint()); });
    shape.set_function("vertexCount", &Geometry::vertexCount);
    repeatable("wallUV", world::method<&Geometry::wallUV>);
    // Place, the two sides on the floor, how much of its light it swallows, and a turn in degrees like that of a box.
    repeatable("joint", [](Geometry& g, float x, float y, float z, float w, float d, float darkness,
                                   sol::optional<float> yaw) {
        g.joint({x, y, z}, w, d, darkness, yaw.value_or(0));
    });
    repeatable("windscreen", [](Geometry& g, float x, float y, float z, float lean, float spacing, float reach) {
        g.windscreen({x, y, z}, lean, spacing, reach);
    });
    repeatable("smooth", [](Geometry& g, float degrees, sol::optional<std::size_t> first) {
        g.smooth(degrees, first.value_or(0));
    });
    // A baked mesh names the model by its content and finds it among the shared ones.
    const auto copy = world::noted("stamp", [](Geometry& g, uint64_t model, double x, double y, double z, double yaw,
                                               std::vector<Color> palette, uint64_t first, uint64_t end) {
        g.stamp(world::shared::model(model), x, y, z, yaw, palette, first, end);
    });
    shape.set_function("stamp", [copy](Geometry& g, Geometry& source, double x, double y, double z, double yaw,
                                    sol::stack_table values, sol::variadic_args range) {
        if (range.size() != 0 && range.size() != 2) throw std::invalid_argument("Expected a triangle range");
        const auto index = [&](int i) {
            const auto v = range.get<double>(i);
            if (!(v >= 0 && v <= source.triangles() && v == std::trunc(v)))
                throw std::invalid_argument("Invalid stamp triangle index");
            return static_cast<std::size_t>(v);
        };
        std::array<Color, 255> palette;
        const auto count = values.size();
        if (!count || count > palette.size()) throw std::invalid_argument("Invalid stamp palette size");
        for (std::size_t i = 0; i < count; ++i)
            palette[i] = color(cornerColor(values.raw_get<double>(i + 1)));
        const auto first = range.size() ? index(0) : 0;
        const auto end = range.size() ? index(1) : source.triangles();
        const std::span colors(palette.data(), count);
        if (!g.journal) return g.stamp(source, x, y, z, yaw, colors, first, end);
        const auto model = world::shared::keep(source);
        g.journal->models.insert(model);
        copy(g, model, x, y, z, yaw, {colors.begin(), colors.end()}, first, end);
    });
    shape.set_function("follow", [](Geometry& g, const HeadField& field, float x, float y, float z, float pitch) {
        unrepeatable(g);
        g.follow(field, {x, y, z}, pitch);
    });
    repeatable("crumple", [](Geometry& g, float x, float y, float z, float w, float h, float d, float dx,
                                     float dy, float dz) { g.crumple({x, y, z}, {w, h, d}, {dx, dy, dz}); });
    // The side, the depth of the inner plane at the lowest and the highest corner, then z, y and rim of each corner.
    shape.set_function("cut", [](Geometry& g, Geometry& part, float side, float low, float high, sol::stack_table corners) {
        unrepeatable(g);
        std::vector<cut::Edge> outline(corners.size() / 3);
        if (outline.size() < 3 || corners.size() % 3) throw std::invalid_argument("Invalid outline");
        int i = 1;
        for (auto& corner : outline) {
            corner.z = corners.raw_get<float>(i++);
            corner.y = corners.raw_get<float>(i++);
            corner.rim = corners.raw_get<float>(i++) > 0;
        }
        g.cut(part, {side, low, high, std::move(outline)});
    });
    repeatable("particle", world::method<&Geometry::particle>);
    // Place and speed, phase and flight time, then width in metres, spread as a share of the speed and cover. The last
    // argument stops the water when the rain is over.
    repeatable("drop", [](Geometry& g, float x, float y, float z, float dx, float dy, float dz, float phase,
                                  float life, float width, float spread, float cover, sol::optional<bool> rain) {
        g.drop({x, y, z}, {dx, dy, dz}, phase, life, look(10 * width, spread, rain.value_or(false) ? 0.25f : 0, cover));
    });
    // Something light that sinks onto this place and slides on over ground that rises with the way. Kind and phase go
    // with it, see shaders/drift.glsl.
    repeatable("drift", [](Geometry& g, float x, float y, float z, float fall, float run, float rise,
                                   float phase, int kind, uint32_t paint) {
        g.drop({x, y, z}, {fall, run, rise}, phase, 100.0f * static_cast<float>(kind), color(0xff000000 | paint));
    });
    // Two points of the curb, the way across the gutter, metres to the drain and the share of water at both points.
    repeatable("stream", [](Geometry& g, float x, float y, float z, float tx, float ty, float tz, float ax,
                                    float az, float way, float end, float share, float last) {
        g.stream({x, y, z}, {tx, ty, tz}, {ax, az}, {way, end}, {share, last});
    });
    // A wave on level water that grows to this radius within its life.
    repeatable("ripple", [](Geometry& g, float x, float y, float z, float phase, float life, float radius,
                                    float cover, sol::optional<bool> rain) {
        g.drop({x, y, z}, {0, 1, 0}, phase, life, look(radius / 2, 0, rain.value_or(false) ? 0.75f : 1, cover));
    });
    // The samples arrive as one Lua table. Note them as plain numbers.
    const auto lay = world::noted("grid", world::method<&Geometry::grid>);
    shape.set_function(
        "grid", [lay](Geometry& g, float x, float z, float step, int side, sol::stack_table values,
                   sol::optional<bool> skirt) {
            if (side < 2 || side > 512 || step <= 0) throw std::invalid_argument("Invalid grid dimensions");
            const auto count = static_cast<size_t>(side * side);
            const bool textured = values.size() == count * 6;
            if (!textured && values.size() != count * 2) throw std::invalid_argument("Invalid grid samples");
            std::vector<Geometry::Sample> samples(count);
            int i = 1;
            for (auto& sample : samples) {
                sample.height = values.raw_get<float>(i++);
                sample.color = color(values.raw_get<uint32_t>(i++));
                if (textured) {
                    sample.uv = {values.raw_get<float>(i++), values.raw_get<float>(i++)};
                    sample.secondary = {values.raw_get<float>(i++), values.raw_get<float>(i++)};
                }
            }
            lay(g, x, z, step, side, samples, textured, skirt.value_or(false));
        });
    repeatable("box", [](Geometry& g, float x, float y, float z, float w, float h, float d,
                                 uint32_t rgb, sol::optional<float> yaw, sol::optional<float> pitch,
                                 sol::optional<float> roll) {
        g.box({x, y, z}, {w, h, d}, rgb, {pitch.value_or(0), yaw.value_or(0), roll.value_or(0)});
    });
    repeatable("tube", [](Geometry& g, float x, float y, float z, float tx, float ty, float tz,
                                  float r, float end, int n,
                                  uint32_t rgb) { g.tube({x, y, z}, {tx, ty, tz}, r, end, n, rgb); });
    repeatable("oval", [](Geometry& g, float x, float y, float z, float w, float h, float d, int n,
                                  uint32_t rgb) { g.oval({x, y, z}, {w, h, d}, n, rgb); });
    shape.set_function("vertexColors", [](Geometry&, sol::variadic_args values) {
        if (values.size() != 3) throw std::invalid_argument("Expected three triangle colors");
        return Geometry::TriangleColors(cornerColor(values.get<double>(0)), cornerColor(values.get<double>(1)),
                                        cornerColor(values.get<double>(2)));
    });
    const auto plain = world::noted("triangle", [](Geometry& g, float x, float y, float z, float bx, float by, float bz,
                                                   float cx, float cy, float cz, uint32_t rgb) {
        g.triangle({x, y, z}, {bx, by, bz}, {cx, cy, cz}, rgb);
    });
    using Corners = std::array<Color, 3>;
    const auto graded = world::noted("graded", [](Geometry& g, float x, float y, float z, float bx, float by, float bz,
                                                  float cx, float cy, float cz, Corners paint) {
        g.triangle({x, y, z}, {bx, by, bz}, {cx, cy, cz}, Geometry::TriangleColors(paint[0], paint[1], paint[2]));
    });
    shape.set_function("triangle", [=](Geometry& g, float x, float y, float z, float bx, float by, float bz,
                                       float cx, float cy, float cz, sol::stack_object paint) {
        if (paint.get_type() == sol::type::number) return plain(g, x, y, z, bx, by, bz, cx, cy, cz, paint.as<uint32_t>());
        const auto& corners = paint.as<const Geometry::TriangleColors&>();
        graded(g, x, y, z, bx, by, bz, cx, cy, cz, {corners.first, corners.second, corners.third});
    });
    shape.set_function("upload", &Geometry::upload);
    shape.set_function("bytes", &Geometry::bytes);
    shape.set_function("release", &Geometry::release);
}
} // namespace rpc
