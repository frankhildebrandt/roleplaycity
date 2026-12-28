#pragma once

#include "ink_wrap_fixture.hpp"

namespace fixture {
// Intersect the actual bind triangles independently of the compositor's band coordinates.
// Rays start inside the limb and hit the closest skin surface in each direction.
struct Probe {
    const Map& map;
    Vector3 origin, down;
    int first, end;

    static Probe limb(const Map& map, Vector3 start, Vector3 end, float t, bool arm) {
        return {map, Vector3Lerp(start, end, t), Vector3Normalize(end - start), map.starts[arm ? 1 : 4],
                map.starts[arm ? 3 : 6]};
    }

    static Probe waist(const Map& map, float height) {
        return {map, map.pelvis + Vector3{0, height, 0}, {0, -1, 0}, map.starts[1], map.starts[4]};
    }

    static constexpr int directions = 360;
    using Ring = std::array<Vector2, directions>;

    Ring row(float offset) const {
        const auto center = origin + down * offset;
        const auto right = Vector3Normalize(Vector3CrossProduct({0, 0, -1}, down));
        const auto front = Vector3CrossProduct(down, right);
        std::vector<int> candidates;
        auto depth = [&](int i) { return Vector3DotProduct(map.points[i].position - center, down); };
        for (int id = first; id < end; ++id) {
            const auto [a, b, c] = map.faces[id].corners;
            const auto [lo, hi] = std::minmax({depth(a), depth(b), depth(c)});
            if (lo <= 0 && hi >= 0) candidates.push_back(id);
        }
        Ring hits{};
        for (int i = 0; i < directions; ++i) {
            const float angle = (i + 0.375f) * DEG2RAD;
            const Ray ray{{}, right * std::sin(angle) + front * std::cos(angle)};
            float best = 220;
            for (int id : candidates) {
                const auto [a, b, c] = map.faces[id].corners;
                auto mm = [&](int j) { return (map.points[j].position - center) * 1000; };
                const auto p = mm(a), q = mm(b), r = mm(c);
                const auto hit = GetRayCollisionTriangle(ray, p, q, r);
                if (!hit.hit || hit.distance >= best) continue;
                best = hit.distance;
                const auto w = Vector3Barycenter(hit.point, p, q, r);
                hits[i] = map.points[a].uv * w.x + map.points[b].uv * w.y + map.points[c].uv * w.z;
            }
            check(best < 220, "Ray missed the bind mesh");
        }
        return hits;
    }

    std::string place(int body, int design, int mm, int rotation = 0, int dye = 9, int strength = 100) const {
        const auto [face, u, v] = map.anchor(surfaces, row(0)[0]);
        check(face >= 0, "Picker missed the surface");
        return code(design, body, face, mm, 512 + rotation, dye, u, v, strength);
    }
};
} // namespace fixture
