#pragma once

#include "shape_field.hpp"

#include <algorithm>
#include <array>
#include <cmath>
#include <cstddef>

namespace rpc {
// Sample the garment once at fitting time. A centimetre grid is fine enough for the placket,
// but smooths embroidery and leaves the existing skinning and seam weights intact.
class JacketPanel {
    static constexpr int width = 31, height = 41;
    using Grid = std::array<std::array<float, width>, height>;
    Grid depth{};
    float shoulder;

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

    // Only spend spare room. Keep fabric clear of the layer beneath it and let the hem hang
    // freely. At a bare neckline or waist, taper towards the unaltered shoulder and armhole.
    void settle(const JacketPanel* under, float allowance) {
        const Grid shape = depth;
        for (int j = 0; j < height; ++j) {
            for (int i = 0; i < width; ++i) {
                float& z = depth[j][i];
                const float inner = under ? under->depth[j][i] : 0;
                const float side = std::abs(i - width / 2);
                const float limit = allowance * smooth(14, 8, side);
                const float fallback = limit * smooth(12, 8, side);
                z = z && inner ? limit : fallback;
            }
        }
        // A button or a folded binding can sit between samples. Share its clearance
        // with the surrounding cloth, limiting the inward pull across one grid cell.
        if (under) {
            for (int j = 1; j < height - 1; ++j) {
                for (int i = 1; i < width - 1; ++i) {
                    const float inner = under->depth[j][i];
                    if (!shape[j][i] || !inner) continue;
                    const float safe = std::max(0.f, shape[j][i] - inner - .007f);
                    for (int y = j - 1; y <= j + 1; ++y)
                        for (int x = i - 1; x <= i + 1; ++x)
                            depth[y][x] = std::min(depth[y][x], safe);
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
                hanging -= .0025f;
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
        return {0, 0, across * smooth(0, 7, h) * smooth(40, 27, h) * smooth(-.053f, -.115f, p.z)};
    }
};
} // namespace rpc
