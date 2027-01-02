// Standalone C++20 checks. The GLB test also loads this file as a shared library.
#include "graphics/torso_detail.hpp"
#include "graphics/torso_shape.hpp"

#include <array>
#include <cstring>
#include <map>
#include <stdexcept>

namespace {
using Normal = std::array<double, 3>;

Normal face(const float* vertices, const unsigned short* indices) {
    const auto* a = vertices + indices[0] * 3;
    const auto* b = vertices + indices[1] * 3;
    const auto* c = vertices + indices[2] * 3;
    const double ux = b[0] - a[0], uy = b[1] - a[1], uz = b[2] - a[2];
    const double vx = c[0] - a[0], vy = c[1] - a[1], vz = c[2] - a[2];
    return {uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx};
}

double dot(const Normal& a, const Normal& b) {
    return a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
}

// Width of a triangle across its longest edge.
double width(const float* vertices, const unsigned short* indices) {
    double longest = 0;
    for (int i = 0; i < 3; ++i) {
        const float *a = vertices + indices[i] * 3, *b = vertices + indices[(i + 1) % 3] * 3;
        longest = std::max<double>(longest, std::hypot(a[0] - b[0], a[1] - b[1], a[2] - b[2]));
    }
    const Normal normal = face(vertices, indices);
    return std::sqrt(dot(normal, normal)) / longest;
}

float shoulder(int body) {
    return body == 1 ? 1.45419f : 1.35414f;
}

void check(bool valid, const char* message) {
    if (!valid) throw std::runtime_error(message);
}

void unchanged(rpc::TorsoShape shape, std::vector<float> p) {
    std::vector<float> n(p.size(), -0.0f);
    n[0] = 0.75f;
    const auto points = p, normals = n;
    rpc::fitTorso(p, n, shape);
    check(std::memcmp(p.data(), points.data(), p.size() * sizeof(float)) == 0, "position changed");
    check(std::memcmp(n.data(), normals.data(), n.size() * sizeof(float)) == 0, "normal changed");
}

// Estimate the transformed tangent plane independently of the analytic normal correction.
void tangentPlane(rpc::TorsoShape shape, float x, float y, float z) {
    constexpr float step = 0.00025f;
    std::vector<float> p{x, y, z};
    for (float d : {-step, step}) {
        p.insert(p.end(), {x + d, y, z + d / 2});
        p.insert(p.end(), {x, y + d, z + d});
    }
    std::vector<float> n(p.size());
    n[0] = 1.0f / 3;
    n[1] = 2.0f / 3;
    n[2] = -2.0f / 3;
    rpc::fitTorso(p, n, shape);
    if (shape.liftL == 0 && shape.liftR == 0)
        check(shape.neckline == 0 ? p[1] == y : p[1] >= y, "unexpected shift in height");
    check(std::abs(n[0] * n[0] + n[1] * n[1] + n[2] * n[2] - 1) < 1e-6f, "non-unit normal");
    for (int i : {3, 6}) {
        float dot = 0;
        for (int j = 0; j < 3; ++j)
            dot += n[j] * (p[i + j + 6] - p[i + j]);
        check(std::abs(dot / (2 * step)) < 0.002f, "normal no longer perpendicular to tangent");
    }
}

// Cover the front, the flanks and the back. The fold itself is a crease without a single tangent plane.
void tangents(const rpc::TorsoShape& shape) {
    for (float x : {-0.172f, -0.06f, shape.opening > 0 ? 0.012f : 0.0f, 0.095f, 0.142f})
        for (float h : {0.016f, 0.074f, 0.11f, 0.139f, 0.198f, 0.258f})
            for (float z : {-0.17f, -0.086f, -0.02f, 0.055f})
                tangentPlane(shape, x, shoulder(shape.body) - h, z);
}

// How far the front moves forward at a distance from the midline and below the shoulder.
float front(const rpc::TorsoShape& shape, float x, float h) {
    return -rpc::TorsoField(shape).at({x, shoulder(shape.body) - h, -0.15f}).z;
}

// A neckline shows two matching forms and a fold that deepens with its slider. Closed cloth ignores the slider.
void fold(rpc::TorsoShape shape) {
    const auto closed = shape;
    float depth = 0;
    for (float cleavage : {-1.0f, -0.5f, 0.0f, 0.5f, 1.0f}) {
        shape.cleavage = cleavage;
        shape.opening = 0;
        for (float x : {0.0f, 0.04f, 0.08f})
            check(front(shape, x, 0.11f) == front(closed, x, 0.11f), "fold under closed cloth");
        shape.opening = 0.08f;
        check(front(shape, 0.02f, 0.101f) == front(closed, 0.02f, 0.101f), "fold below the neckline");
        shape.opening = 1;
        const float middle = front(shape, 0, 0.11f), half = front(shape, 0.04f, 0.11f), side = front(shape, 0.08f, 0.11f);
        check(side == front(shape, -0.08f, 0.11f), "uneven forms");
        check(middle < half && half < side && side - middle > depth, "fold too shallow");
        depth = side - middle;
    }
}

// Taut cloth keeps clear of the breastbone and meets the form again where it rests on both sides.
void bridge(rpc::TorsoShape shape, float edge, float reach) {
    auto cloth = shape;
    cloth.taut = edge;
    const auto at = [&](const rpc::TorsoShape& form, float x, float h) {
        return -rpc::TorsoField(form).at({x, shoulder(form.body) - h, -0.15f}).z;
    };
    for (float h : {edge, 0.08f, 0.11f, 0.14f}) {
        check(at(cloth, 0, h) >= at(shape, 0, h), "taut cloth sinks into the skin");
        for (float x : {reach, 0.09f, 0.13f})
            for (float side : {-x, x})
                check(std::abs(at(cloth, side, h) - at(shape, side, h)) < 1e-6f, "taut cloth leaves the form");
    }
    check(at(cloth, 0, 0.11f) > at(shape, 0, 0.11f) + 0.008f, "taut cloth sticks to the breastbone");
    check(at(cloth, 0, 0.11f) < at(shape, reach, 0.11f), "taut cloth stands in front of both sides");
}

// Between uneven sides a point can stay in place while the surface around it turns.
void tilt() {
    tangentPlane({1, 0, 0, 0, 1, -1, 0, 0, -0.5f, 1}, 0, shoulder(1) - 0.11f, -0.15f);
}

// The field must have faded out where it ends: at the shoulder, the waist and both sides.
void border(const rpc::TorsoShape& shape) {
    constexpr float inside = 0.0001f;
    const float width = shape.body == 1 ? 0.210f : 0.190f;
    auto faded = [&](float x, float h) {
        const auto move = rpc::TorsoField(shape).at({x, shoulder(shape.body) - h, -0.15f});
        check(std::hypot(move.x, move.y, move.z) < 0.0001f, "field cut off at its border");
    };
    for (float x : {-0.12f, -0.05f, 0.0f, 0.05f, 0.12f})
        for (float h : {inside, 0.295f - inside})
            faded(x, h);
    for (float h : {0.05f, 0.11f, 0.17f, 0.23f})
        for (float x : {inside - width, width - inside})
            faded(x, h);
}

// Length of all edges without a partner in the same place. A crack between refined neighbours adds to it.
double rim(const std::vector<float>& points, const std::vector<std::uint16_t>& faces) {
    using Point = std::array<float, 3>;
    std::map<std::pair<Point, Point>, int> edges;
    auto point = [&](std::size_t i) {
        const float* p = &points[3 * faces[i]];
        return Point{p[0], p[1], p[2]};
    };
    for (std::size_t i = 0; i < faces.size(); ++i)
        ++edges[std::minmax(point(i), point(i % 3 == 2 ? i - 2 : i + 1))];
    double length = 0;
    for (const auto& [ends, uses] : edges) {
        const auto& [a, b] = ends;
        if (uses % 2) length += std::hypot(a[0] - b[0], a[1] - b[1], a[2] - b[2]);
    }
    return length;
}
} // namespace

// Refine separate parts of one outfit and return how much their open edges have grown, in metres.
extern "C" double openSeams(int body, const float* points, int count, const unsigned short* indices,
                            int triangles) {
    std::vector<float> p(points, points + count);
    std::vector<std::uint16_t> faces(indices, indices + 3 * triangles);
    const double before = rim(p, faces);
    const rpc::TorsoField field({body, 0, 1, 1, 1, -1, -1, 1, 1, 1});
    const rpc::TorsoDetail detail(p, faces, field);
    return p.size() > static_cast<std::size_t>(count) ? std::abs(rim(p, faces) - before) : -1;
}

// Run the GLB test on the production code and compare each triangle with its already morphed input.
// A neckline refines each shape first, like SkinMesh. The original vertices stay in front. Its steep fold may
// stretch the skin further, and turn slivers below 2 mm or cloth facing the body, which nobody can see.
extern "C" int fitPoints(int body, const float* controls, int shapes, int stride, float* points,
                         float* normals, const unsigned short* indices, int triangles) {
    const auto* c = controls;
    rpc::TorsoShape shape{body, c[0], c[1], c[2], c[3], c[4], c[5], c[6], c[7], c[8]};
    shape.taut = c[9];
    const rpc::TorsoField field(shape);
    for (int s = 0; s < shapes; ++s, points += stride, normals += stride) {
        std::vector<float> p(points, points + stride), n(normals, normals + stride);
        std::vector<std::uint16_t> faces(indices, indices + 3 * triangles);
        if (field.open()) rpc::TorsoDetail(p, faces, field).extend(n, 3);
        const auto source = p;
        rpc::fitTorso(p, n, shape);
        for (std::size_t i = 0; i < p.size(); i += 3) {
            if (p[i] == source[i] && p[i + 1] == source[i + 1] && p[i + 2] == source[i + 2]) continue;
            const Normal normal{n[i], n[i + 1], n[i + 2]};
            if (!(std::abs(dot(normal, normal) - 1) < 1e-6)) return -2;
        }
        for (std::size_t f = 0; f < faces.size(); f += 3) {
            const auto before = face(source.data(), &faces[f]), after = face(p.data(), &faces[f]);
            const double area = dot(before, before), fitted = dot(after, after);
            if (field.open() && (before[2] > 0 || width(p.data(), &faces[f]) < 0.002)) continue;
            const double stretch = field.open() ? 16 : 9;
            if (!(dot(before, after) > 0 && fitted > 0.04 * area && fitted < stretch * area)) return s;
        }
        std::copy_n(p.begin(), stride, points);
        std::copy_n(n.begin(), stride, normals);
    }
    return -1;
}

int main() {
    unchanged({0, 1, 1, 1, 1, 1, 1, 1}, {0, 1.27f, -0.15f});
    tilt();
    for (int body : {1, 2}) {
        unchanged({body, 0, 0}, {-0.0f, shoulder(body) - 0.13f, -0.15f});
        unchanged({body, 0, 0, 0, 1, 0, -1, 0}, {0.08f, shoulder(body) - 0.13f, -0.15f});
        unchanged({body, 0, 0, 0, 0, -1, 0, 1}, {-0.08f, shoulder(body) - 0.13f, -0.15f});
        unchanged({body, 0, 0, 0, 1, -1, 1, -1}, {0, shoulder(body) - 0.13f, -0.15f});
        unchanged({body, 0, 0, 0, 0, 0, 0, 0, 1}, {0.03f, shoulder(body) - 0.11f, -0.15f});
        unchanged({body, 0, 0, 0, 0, 0, 0, 0, 0, 0.22f, 0, 1}, {0.09f, shoulder(body) - 0.11f, -0.15f});
        unchanged({body, 0, 1.5f, 0.5f, 0, 0, 0, 0, 0, 1.0f, 0, 1}, {0.066f, shoulder(body) - 0.15f, -0.18f});
        {
            const rpc::TorsoShape lifted{body, 0, 1.5f, 0, 0, 0, 1, -1, 0, 1.0f, 0, 1};
            const auto leftMove = rpc::TorsoField(lifted).at({-0.066f, shoulder(body) - 0.16f, -0.18f});
            const auto rightMove = rpc::TorsoField(lifted).at({0.066f, shoulder(body) - 0.16f, -0.18f});
            const auto lowerLift = rpc::TorsoField(lifted).at({-0.066f, shoulder(body) - 0.20f, -0.18f});
            check(leftMove.y > 0.020f && rightMove.y < -0.020f, "sculpted lift missed breast apex");
            check(lowerLift.y > 0.015f && lowerLift.y <= leftMove.y + 0.002f, "sculpted lift squashed breast");
            border(lifted);
            const rpc::TorsoShape closer{body, 0, 1.5f, 0, 0, 0, 0, 0, 0, 1.0f, 1, 1};
            const auto closeMove = rpc::TorsoField(closer).at({0.066f, shoulder(body) - 0.16f, -0.18f});
            check(closeMove.x < -0.012f, "sculpted spacing did not pull breast inward");
            border(closer);
            for (float opening : {0.f, .055f, .112f}) {
                auto shirt = closer;
                shirt.opening = opening;
                const auto point = rpc::Offset{.066f, shoulder(body) - .16f, -.18f};
                check(std::abs(rpc::TorsoField(shirt).at(point).x - closeMove.x) < 1e-6f,
                      "shirt neckline changed the support beneath it");
                shirt = lifted;
                shirt.opening = opening;
                check(std::abs(rpc::TorsoField(shirt).at(point).y - rightMove.y) < 1e-6f,
                      "shirt neckline reset the lift of one cup");
            }
            const rpc::TorsoShape fuller{body, 0, 1.5f, 0, 1, -1, 0, 0, 0, 1.0f, 0, 1};
            const auto leftVol = rpc::TorsoField(fuller).at({-0.066f, shoulder(body) - 0.16f, -0.18f});
            const auto rightVol = rpc::TorsoField(fuller).at({0.066f, shoulder(body) - 0.16f, -0.18f});
            check(leftVol.z < -0.013f && rightVol.z > 0.013f, "sculpted volume missed breast apex");
            border(fuller);
        }
        for (float chest : {-1.0f, 0.0f, 0.5f, 1.0f, 5.0f / 3.0f}) {
            for (float bust : {-1.0f, -0.25f, 0.0f, 1.0f, 5.0f / 3.0f}) {
                for (float neckline : {0.0f, 0.25f, 0.5f, 0.75f, 1.0f}) {
                    const rpc::TorsoShape symmetric{body, chest, bust, neckline};
                    if (bust > 0) fold(symmetric);
                    if (bust > 0)
                        bridge({body, chest, bust, neckline, 0, 0, 0, 0, 0, 1}, 0.048f,
                               (body == 1 ? 0.080f : 0.086f) - 0.010f * neckline);
                    for (float opening : {0.0f, 0.08f, 1.0f}) {
                        const float cleavage = neckline - 0.5f;
                        for (float gather : {-1.0f, 0.0f, 1.0f, 2.0f}) {
                            const rpc::TorsoShape opposite{body, chest, bust,     neckline, 1,     -1,
                                                           -1,   1,     cleavage, opening,  gather};
                            unchanged(opposite, {0, shoulder(body) + 0.01f, -0.1f, 0.22f, shoulder(body) - 0.1f, 0, 0,
                                                 shoulder(body) - 0.3f, 0});
                            border(opposite);
                            auto taut = opposite;
                            taut.taut = 0.048f;
                            border(taut);
                            tangents(opposite);
                            tangents({body, chest, bust, neckline, 0, 0, 0, 0, cleavage, opening, gather});
                        }
                    }
                }
            }
        }
    }
}
