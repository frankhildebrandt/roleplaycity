#pragma once

#include "rib_fit.hpp"

#include <algorithm>
#include <array>
#include <cmath>
#include <cstddef>
#include <memory>

namespace rpc {
// Sample the garment once at fitting time. A centimetre grid is fine enough for the placket,
// but smooths embroidery and leaves the existing skinning and seam weights intact.
class JacketPanel {
    static constexpr int width = 31, height = 41;
    using Grid = std::array<std::array<float, width>, height>;
    Grid depth{};
    float shoulder;
    std::unique_ptr<RibFit> wrap;

    Offset project(const float* p) const {
        return {p[0] * 100 + width / 2, (shoulder - p[1]) * 100 + 2, -p[2]};
    }

    void triangle(Offset a, Offset b, Offset c, bool lining) {
        const float det = (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x);
        if (std::abs(det) < 1e-6f || std::max({a.z, b.z, c.z}) < .055f) return;
        const int right = std::min(width - 1, int(std::floor(std::max({a.x, b.x, c.x}))));
        const int bottom = std::min(height - 1, int(std::floor(std::max({a.y, b.y, c.y}))));
        const int left = std::max(0, int(std::ceil(std::min({a.x, b.x, c.x}))));
        const int top = std::max(0, int(std::ceil(std::min({a.y, b.y, c.y}))));
        for (int j = top; j <= bottom; ++j) {
            for (int i = left; i <= right; ++i) {
                const float u = ((i - a.x) * (c.y - a.y) - (j - a.y) * (c.x - a.x)) / det;
                const float v = ((j - a.y) * (b.x - a.x) - (i - a.x) * (b.y - a.y)) / det;
                if (u < -1e-5f || v < -1e-5f || u + v > 1.00001f) continue;
                const float z = a.z + u * (b.z - a.z) + v * (c.z - a.z);
                float& sample = depth[j][i];
                if (z > .055f && (!sample || (lining ? z < sample : z > sample))) sample = z;
            }
        }
    }

    static float smooth(float a, float b, float v) {
        const float t = std::clamp((v - a) / (b - a), 0.f, 1.f);
        return t * t * (3 - 2 * t);
    }

  public:
    JacketPanel(int body, const std::vector<float>& points, const std::vector<unsigned short>& indices,
                bool lining = false)
        : shoulder(body == 2 ? 1.35414f : 1.45419f) {
        auto vertex = [&](std::size_t i) { return project(&points[3 * indices[i]]); };
        for (std::size_t i = 0; i < indices.size(); i += 3)
            triangle(vertex(i), vertex(i + 1), vertex(i + 2), lining);
    }

    void measureWrap(const std::vector<float>& points, const std::vector<unsigned short>& indices, bool outer) {
        wrap = std::make_unique<RibFit>(shoulder, points, indices, outer);
    }

    // A vest can leave part of the shirt uncovered beneath a jacket.
    void include(const JacketPanel& shirt) {
        for (int j = 0; j < height; ++j)
            for (int i = 0; i < width; ++i)
                depth[j][i] = std::max(depth[j][i], shirt.depth[j][i]);
    }

    void cover(std::vector<float>& points, std::vector<float>& normals,
               const std::vector<unsigned short>& indices, float softness) const {
        if (!wrap) return;
        RibFit cloth(shoulder, points, indices, true);
        cloth.cover(*wrap, softness);
        fitField(points, normals, cloth);
    }

    // A fitted top can project beyond the original jacket. Follow both the cloth and its exposed skin.
    // Other linings only consume spare room. Keep the hem free and taper towards the shoulder and armhole.
    void settle(const JacketPanel* under, float allowance, const JacketPanel* exposed = nullptr) {
        const Grid shape = depth;
        // On an open front the sewn-in ease can be wider than the garment below.
        // Taper the extra travel out before the shoulder, side seam and waist.
        auto contact = [&](int i, int j) {
            if (!exposed || allowance <= 0) return 0.f;
            return smooth(14, 8, std::abs(i - width / 2)) * smooth(3, 10, j) * smooth(24, 16, j);
        };
        for (int j = 0; j < height; ++j) {
            for (int i = 0; i < width; ++i) {
                float& z = depth[j][i];
                const float inner = under ? under->depth[j][i] : 0;
                const float side = std::abs(i - width / 2);
                const float limit = allowance * smooth(14, 8, side);
                const float fallback = limit * smooth(12, 8, side);
                z = z && inner ? limit : fallback;
                if (shape[j][i] && inner) z = std::lerp(z, .060f, contact(i, j));
            }
        }
        // A button or a folded binding can sit between samples. Share its clearance
        // with the surrounding cloth, limiting the inward pull across one grid cell.
        if (under) {
            for (int j = 1; j < height - 1; ++j) {
                for (int i = 1; i < width - 1; ++i) {
                    const float inner = std::max(under->depth[j][i], exposed ? exposed->depth[j][i] : 0.f);
                    if (!shape[j][i] || !inner) continue;
                    const float weight = contact(i, j);
                    const float clearance = shape[j][i] - inner - std::lerp(.007f, .003f, weight);
                    const float safe = exposed ? std::max(-.045f, clearance) : std::max(0.f, clearance);
                    for (int y = j - 1; y <= j + 1; ++y)
                        for (int x = i - 1; x <= i + 1; ++x) {
                            const float slope = .008f * weight * (std::abs(x - i) + std::abs(y - j));
                            depth[y][x] = std::min(depth[y][x], safe + slope);
                        }
                }
            }
        }
        // Once the fabric has passed a convex section, gravity holds the unsupported
        // length nearly vertical. A free edge can bridge a dip without following the ribs.
        for (int i = 1; i < width - 1; ++i) {
            float hanging = 0;
            const float edge = smooth(15, 10, std::abs(i - width / 2));
            for (int j = 7; j < height; ++j) {
                const float z = shape[j][i];
                hanging -= std::lerp(.0025f, .005f, contact(i, j));
                if (!z) continue;
                float& move = depth[j][i];
                hanging = std::max(hanging, z - move);
                move -= edge * std::clamp(hanging - (z - move), 0.f, .056f);
            }
        }
        // Extend the last measured fold into the opening. The edge itself often falls
        // between two grid samples, and its buttons can sit just beyond the cloth.
        for (int j = 0; j < height; ++j) {
            for (int side : {-1, 1}) {
                int edge = width / 2 + side * 11;
                for (int i = edge - side; i != width / 2; i -= side) {
                    if (shape[j][i]) edge = i;
                    else if (shape[j][edge]) depth[j][i] = depth[j][edge];
                }
            }
        }
        const Grid room = depth;
        // Spread the available ease across adjacent samples so studs, fringe and seams
        // travel with the panel instead of being compressed independently.
        for (int n = 0; n < 4; ++n) {
            const Grid prev = depth;
            for (int j = 1; j < height - 1; ++j)
                for (int i = 1; i < width - 1; ++i)
                    depth[j][i] = std::min(room[j][i],
                        .2f * (prev[j][i] + prev[j - 1][i] + prev[j + 1][i] + prev[j][i - 1] + prev[j][i + 1]));
        }
    }

    Offset at(const Offset& p) const {
        const float x = 100 * p.x + width / 2, h = (shoulder - p.y) * 100 + 2;
        if (x <= 0 || x >= width - 1 || h <= 0 || h >= height - 1 || p.z >= -.053f) return {};
        const int i = int(x), j = int(h);
        auto span = [&](int row) { return std::lerp(depth[row][i], depth[row][i + 1], x - i); };
        const float across = std::lerp(span(j), span(j + 1), h - j);
        return Offset{0, 0, across * smooth(0, 7, h) * smooth(40, 27, h) * smooth(-.053f, -.115f, p.z)};
    }
};
} // namespace rpc
