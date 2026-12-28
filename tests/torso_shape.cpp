// Standalone C++20 checks. The GLB test also loads this file as a shared library.
#include "graphics/torso_shape.hpp"

#include <array>
#include <cstring>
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
        check(std::abs(dot / (2 * step)) < 0.001f, "normal no longer perpendicular to tangent");
    }
}
} // namespace

// Run the GLB test on the production code and compare each triangle with its already morphed input.
extern "C" int fitPoints(int body, const float* controls, int shapes, int stride, float* points,
                         float* normals, const unsigned short* indices, int triangles) {
    const auto count = shapes * stride;
    std::vector<float> p(points, points + count), n(normals, normals + count);
    const auto* c = controls;
    rpc::fitTorso(p, n, {body, c[0], c[1], c[2], c[3], c[4], c[5], c[6]});
    for (int i = 0; i < count; i += 3) {
        if (p[i] == points[i] && p[i + 1] == points[i + 1] && p[i + 2] == points[i + 2]) continue;
        const Normal normal{n[i], n[i + 1], n[i + 2]};
        if (!(std::abs(dot(normal, normal) - 1) < 1e-6)) return -2;
    }
    for (int s = 0; s < shapes; ++s) {
        for (int f = 0; f < triangles; ++f) {
            const auto before = face(points + s * stride, indices + 3 * f);
            const auto after = face(p.data() + s * stride, indices + 3 * f);
            const double area = dot(before, before), fitted = dot(after, after);
            if (!(dot(before, after) > 0 && fitted > 0.04 * area && fitted < 9 * area))
                return s * triangles + f;
        }
    }
    std::copy(p.begin(), p.end(), points);
    std::copy(n.begin(), n.end(), normals);
    return -1;
}

int main() {
    unchanged({0, 1, 1, 1, 1, 1, 1, 1}, {0, 1.27f, -0.15f});
    for (int body : {1, 2}) {
        const float shoulder = body == 1 ? 1.45419f : 1.35414f;
        unchanged({body, 0, 0}, {-0.0f, shoulder - 0.13f, -0.15f});
        unchanged({body, 0, 0, 0, 1, 0, -1, 0}, {0.08f, shoulder - 0.13f, -0.15f});
        unchanged({body, 0, 0, 0, 0, -1, 0, 1}, {-0.08f, shoulder - 0.13f, -0.15f});
        unchanged({body, 0, 0, 0, 1, -1, 1, -1}, {0, shoulder - 0.13f, -0.15f});
        for (float chest : {-1.0f, 0.0f, 0.5f, 1.0f}) {
            for (float bust : {-1.0f, -0.25f, 0.0f, 1.0f}) {
                for (float neckline : {0.0f, 0.25f, 0.5f, 0.75f, 1.0f}) {
                    const rpc::TorsoShape symmetric{body, chest, bust, neckline};
                    const rpc::TorsoShape opposite{body, chest, bust, neckline, 1, -1, -1, 1};
                    unchanged(opposite,
                              {0, shoulder + 0.01f, -0.1f, 0.22f, shoulder - 0.1f, 0, 0, shoulder - 0.3f, 0});
                    for (float x : {-0.172f, -0.06f, 0.0f, 0.095f, 0.142f})
                        for (float h : {0.016f, 0.074f, 0.11f, 0.139f, 0.198f, 0.258f})
                            for (float z : {-0.17f, -0.086f, -0.02f, 0.055f}) {
                                tangentPlane(symmetric, x, shoulder - h, z);
                                tangentPlane(opposite, x, shoulder - h, z);
                            }
                }
            }
        }
    }
}
