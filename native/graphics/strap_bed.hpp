#pragma once

#include "rigid.hpp"
#include "shape_field.hpp"
#include "shirt_fit.hpp"
#include "sheer_map.hpp"

#include <algorithm>
#include <array>
#include <cmath>
#include <memory>
#include <numbers>
#include <unordered_map>
#include <utility>
#include <vector>

namespace rpc {
// Collects the finished clothes of one figure and lays straps, corsets and their fittings on top of them.
// All coordinates are metres in the bind pose.
class StrapBed : public std::enable_shared_from_this<StrapBed> {
    static constexpr float cell = .03f, inward = .025f, outward = .075f, clearance = .0022f, flat = .004f;
    using Face = std::array<Offset, 3>;
    using Cells = std::unordered_map<long, std::vector<int>>;
    float bottom;
    bool covered;
    std::vector<Face> faces;
    Cells cells;

    static float dot(const Offset& a, const Offset& b) { return a.x * b.x + a.y * b.y + a.z * b.z; }
    static Offset cross(const Offset& a, const Offset& b) {
        return {a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x};
    }
    static long key(int x, int y, int z) { return ((x + 512L) << 20) + ((y + 512L) << 10) + z + 512L; }
    static int index(float v, float size) { return int(std::floor(v / size)); }

    // The outermost cloth along the ray, measured from the point itself.
    float lift(const Offset& p, const Offset& out) const {
        const Offset from = p - out * inward;
        constexpr float reach = inward + outward;
        float most = 0;
        long last = -1;
        for (int step = 0; step <= 10; ++step) {
            const Offset q = from + out * (reach * step / 10);
            const long at = key(index(q.x, cell), index(q.y, cell), index(q.z, cell));
            if (std::exchange(last, at) == at) continue;
            const auto found = cells.find(at);
            if (found == cells.end()) continue;
            for (int i : found->second) {
                const auto& [a, b, c] = faces[i];
                const Offset u = b - a, v = c - a, n = cross(out, v);
                const float det = dot(u, n);
                if (std::abs(det) < 1e-12f) continue;
                const Offset s = from - a;
                const float x = dot(s, n) / det;
                const Offset m = cross(s, u);
                const float y = dot(out, m) / det;
                if (x < -1e-4f || y < -1e-4f || x + y > 1.0001f) continue;
                const float hit = dot(v, m) / det;
                if (hit >= 0 && hit <= reach) most = std::max(most, hit);
            }
        }
        return most > 0 ? most - inward : -1;
    }

  public:
    // Below a jacket, "covered" presses bows and knots flat against the back.
    StrapBed(int body, bool covered)
        : bottom((body == 2 ? shirt::female : shirt::male).hip - .12f), covered(covered) {}

    void add(const Silhouette& layer) {
        auto point = [&](int i) {
            const float* p = &layer.positions[3 * layer.indices[i]];
            return Offset{p[0], p[1], p[2]};
        };
        for (std::size_t i = 0; i + 2 < layer.indices.size(); i += 3) {
            const Face face{point(i), point(i + 1), point(i + 2)};
            const Offset middle = (face[0] + face[1] + face[2]) * (1 / 3.f);
            // A sleeve hangs beside the trunk and never carries a strap.
            const float sleeve = layer.arm[layer.indices[i]] + layer.arm[layer.indices[i + 1]] + layer.arm[layer.indices[i + 2]];
            if (middle.y < bottom || sleeve > 2.1f) continue;
            const int id = int(faces.size());
            faces.push_back(face);
            const auto [ax, bx] = std::minmax({face[0].x, face[1].x, face[2].x});
            const auto [ay, by] = std::minmax({face[0].y, face[1].y, face[2].y});
            const auto [az, bz] = std::minmax({face[0].z, face[1].z, face[2].z});
            for (int x = index(ax, cell); x <= index(bx, cell); ++x)
                for (int y = index(ay, cell); y <= index(by, cell); ++y)
                    for (int z = index(az, cell); z <= index(bz, cell); ++z) cells[key(x, y, z)].push_back(id);
        }
    }

    // How far the clothes stand out level along (x, z) between two heights, within a strip around that direction.
    float reach(float x, float z, float low, float high, float half) const {
        float most = 0;
        for (const auto& face : faces)
            for (const auto& p : face)
                if (p.y >= low && p.y <= high && std::abs(p.z * x - p.x * z) <= half) most = std::max(most, p.x * x + p.z * z);
        return most;
    }

    // Lift every point by the same smooth distance as its surroundings, as taut leather bridges small folds.
    // Crossing straps and seams keep their order. Metal fittings return to the shape of the neutral cut.
    void settle(std::vector<float>& positions, std::vector<float>& normals, const std::vector<float>& neutral,
                const std::vector<float>& smooth, const std::vector<float>& uv) const {
        const auto points = unpack(positions);
        auto turned = unpack(normals);
        const std::size_t count = points.size();
        for (std::size_t i = 0; i < count; ++i)
            if (uv[2 * i] >= 9.5f) turned[i] = outside(uv[2 * i + 1]);
        // One direction for the whole width of a strap keeps its edges parallel.
        auto out = Neighbours(points, .036f).smooth(Neighbours(points, .014f).smooth(turned));
        std::vector<float> need(count);
        for (std::size_t i = 0; i < count; ++i) {
            const float length = std::sqrt(dot(out[i], out[i]));
            out[i] = length > 1e-6f ? out[i] * (1 / length) : turned[i];
            need[i] = std::max(0.f, lift(points[i], out[i]) + clearance);
        }
        // Wide panels leave gaps of several centimetres between their points on a broad back.
        need = Neighbours(points, .026f).smooth(Neighbours(points, .030f).most(need));
        std::vector<Offset> result(count);
        for (std::size_t i = 0; i < count; ++i) result[i] = points[i] + out[i] * need[i];
        const auto original = unpack(neutral), facing = unpack(smooth);
        for (const auto& [id, fitting] : fittings(uv)) {
            Offset direction;
            float most = 0;
            for (int i : fitting) {
                direction = direction + out[i];
                most = std::max(most, need[i]);
            }
            const Offset move = direction * (most / std::max(1e-6f, std::sqrt(dot(direction, direction))));
            restore(fitting, points, original, facing, move, result, turned);
        }
        if (covered) flatten(result, out);
        pack(result, positions);
        pack(turned, normals);
    }

  private:
    void flatten(std::vector<Offset>& points, const std::vector<Offset>& out) const {
        for (std::size_t i = 0; i < points.size(); ++i) {
            const float height = -lift(points[i], out[i]);
            if (points[i].z > 0 && height > flat && height < inward) points[i] = points[i] - out[i] * (height - flat);
        }
    }

    static std::vector<Offset> unpack(const std::vector<float>& data) {
        std::vector<Offset> result(data.size() / 3);
        for (std::size_t i = 0; i < result.size(); ++i) result[i] = {data[3 * i], data[3 * i + 1], data[3 * i + 2]};
        return result;
    }

    static void pack(const std::vector<Offset>& from, std::vector<float>& to) {
        for (std::size_t i = 0; i < from.size(); ++i) std::copy_n(&from[i].x, 3, &to[3 * i]);
    }

    // The second texture coordinate of a fitting packs its direction away from the body: whole degrees around the
    // upright axis and the elevation as the fraction.
    static Offset outside(float code) {
        constexpr float degree = std::numbers::pi_v<float> / 180;
        const float around = std::floor(code) * degree, up = ((code - std::floor(code)) * 200 - 95) * degree;
        return {std::cos(up) * std::sin(around), std::sin(up), -std::cos(up) * std::cos(around)};
    }

    // Every fitting carries its own number from 10 upwards as the first texture coordinate.
    static std::unordered_map<int, std::vector<int>> fittings(const std::vector<float>& uv) {
        std::unordered_map<int, std::vector<int>> result;
        for (std::size_t i = 0; i < uv.size() / 2; ++i)
            if (uv[2 * i] >= 9.5f) result[int(std::lround(uv[2 * i]))].push_back(int(i));
        return result;
    }

    // Keep the size of a ring or a buckle on every figure. Only its place and its direction follow the body.
    static void restore(const std::vector<int>& fitting, const std::vector<Offset>& points,
                        const std::vector<Offset>& neutral, const std::vector<Offset>& smooth, const Offset& move,
                        std::vector<Offset>& result, std::vector<Offset>& turned) {
        Offset from, to;
        for (int i : fitting) {
            from = from + neutral[i] * (1.f / fitting.size());
            to = to + points[i] * (1.f / fitting.size());
        }
        Rigid rotation;
        for (int i : fitting) rotation.add(neutral[i] - from, points[i] - to);
        if (!rotation.solve()) return;
        for (int i : fitting) {
            result[i] = to + move + rotation.turn(neutral[i] - from);
            turned[i] = rotation.turn(smooth[i]);
        }
    }

    // Weighs the points around each point of a cloud. The influence ends at the given radius.
    class Neighbours {
        const std::vector<Offset>& points;
        float radius;
        Cells around;

        long at(const Offset& p, int x, int y, int z) const {
            return key(index(p.x, radius) + x, index(p.y, radius) + y, index(p.z, radius) + z);
        }

        template <class Use>
        void visit(std::size_t i, Use&& use) const {
            for (int x = -1; x <= 1; ++x)
                for (int y = -1; y <= 1; ++y)
                    for (int z = -1; z <= 1; ++z) {
                        const auto found = around.find(at(points[i], x, y, z));
                        if (found == around.end()) continue;
                        for (int j : found->second) {
                            const Offset d = points[j] - points[i];
                            const float share = 1 - dot(d, d) / (radius * radius);
                            if (share > 0) use(j, share);
                        }
                    }
        }

      public:
        Neighbours(const std::vector<Offset>& points, float radius) : points(points), radius(radius) {
            for (std::size_t i = 0; i < points.size(); ++i) around[at(points[i], 0, 0, 0)].push_back(int(i));
        }

        template <class Value>
        std::vector<Value> smooth(const std::vector<Value>& data) const {
            std::vector<Value> result(data.size());
            for (std::size_t i = 0; i < data.size(); ++i) {
                float total = 0;
                visit(i, [&](int j, float share) {
                    result[i] = result[i] + data[j] * share;
                    total += share;
                });
                result[i] = result[i] * (1 / total);
            }
            return result;
        }

        std::vector<float> most(const std::vector<float>& data) const {
            auto result = data;
            for (std::size_t i = 0; i < data.size(); ++i)
                visit(i, [&](int j, float) { result[i] = std::max(result[i], data[j]); });
            return result;
        }
    };
};
} // namespace rpc
