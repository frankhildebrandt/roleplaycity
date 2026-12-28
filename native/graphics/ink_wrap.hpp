#pragma once

#include "ink_section.hpp"
#include <utility>

namespace rpc::tattoos {
struct BandFace {
    int id;
    std::array<Vector2, 3> uv;
};

// Chart coordinates are a fraction of a turn and a distance in metres. They depend on
// the bind pose, never on a UV island's orientation or on the current animation.
class BandChart {
    static constexpr float step = 0.01f;
    std::vector<float> lengths;

    // Interpolate the section normal through a bent elbow or knee.
    struct Axis {
        Vector3 bend, upper, lower, middle;

        explicit Axis(const Limb& limb)
            : bend(limb.bend), upper(Vector3Normalize(bend - limb.root)),
              lower(Vector3Normalize(limb.end - bend)), middle(Vector3Normalize(upper + lower)) {}

        Vector3 down(Vector3 delta) const {
            const float blend = std::clamp(0.5f + Vector3DotProduct(delta, middle) / 0.18f, 0.0f, 1.0f);
            return Vector3Normalize(Vector3Lerp(upper, lower, blend));
        }

        Vector2 polar(Vector3 point) const {
            const auto v = point - bend, axis = down(v);
            const auto right = Vector3Normalize(Vector3CrossProduct({0, 0, -1}, axis));
            const auto front = Vector3CrossProduct(axis, right);
            return {std::atan2(Vector3DotProduct(v, right), Vector3DotProduct(v, front)) / (2 * PI),
                    Vector3DotProduct(v, axis)};
        }
    };

    // The longest run of closed sections stops before a limb joins the trunk.
    int measure(std::vector<Section>& cuts) {
        int first = 0, start = 0, count = 0;
        for (int i = 0; i < int(cuts.size()); ++i) {
            if (!cuts[i].close()) start = i + 1;
            if (i - start + 1 > count) {
                count = i - start + 1;
                first = start;
            }
        }
        for (int i = first; i < first + count; ++i)
            lengths.push_back(cuts[i].circumference());
        top += first * step;
        bottom = top + (count - 1) * step;
        return first;
    }

    std::pair<int, float> interval(float y) const {
        const float k = std::clamp((y - top) / step, 0.0f, float(lengths.size() - 1));
        const int i = std::min(int(k), int(lengths.size()) - 2);
        return {i, k - i};
    }

  public:
    enum Region { Arm, Leg, Trunk };
    std::vector<BandFace> faces;
    float top, bottom;

    BandChart(const Map& map, const Limb& limb, Region region) {
        const Axis axis(limb);
        top = -Vector3Distance(limb.root, limb.bend);
        const float end = Vector3Distance(limb.end, limb.bend) + (region == Arm ? 0.015f : 0);
        std::vector<Section> cuts(1 + int((end - top) / step));
        for (int part = 0; part < surfaces; ++part) {
            if (region == Arm && part > 2) continue;
            if (region == Leg && part < 4) continue;
            if (region == Trunk && (part == 0 || part == 2 || part == 5)) continue;
            for (int id = map.starts[part]; id < map.starts[part + 1]; ++id) {
                const auto& face = map.faces[id];
                const auto [a, b, c] = face.corners;
                const auto p = (map.points[a].position + map.points[b].position + map.points[c].position) / 3;
                if (region != Trunk && p.x * limb.root.x <= 0) continue;
                if (region == Arm) {
                    const auto v = p - axis.bend;
                    if (Vector3LengthSqr(Vector3CrossProduct(v, axis.down(v))) > 0.1f * 0.1f) continue;
                }
                std::array<Vector2, 3> uv;
                for (int i = 0; i < 3; ++i) {
                    uv[i] = axis.polar(map.points[face.corners[i]].position);
                    if (i) uv[i].x -= std::round(uv[i].x - uv[0].x);
                }
                const auto [lo, hi] = std::minmax({uv[0].y, uv[1].y, uv[2].y});
                if (lo > end || hi < top) continue;
                const int start = std::max(0, int((lo - top) / step));
                for (int i = start; i < int(cuts.size()) && top + i * step <= hi; ++i)
                    cuts[i].cut(map, face, uv, top + i * step);
                faces.push_back({id, uv});
            }
        }
        const int first = measure(cuts);
        if (lengths.size() < 2) {
            faces.clear();
            return;
        }
        for (auto& face : faces) {
            for (auto& p : face.uv) {
                const auto [i, t] = interval(p.y);
                p.x = std::lerp(cuts[first + i].phase(p.x), cuts[first + i + 1].phase(p.x), t);
            }
        }
    }

    const BandFace* find(int id) const {
        const auto it = std::lower_bound(faces.begin(), faces.end(), id,
                                         [](const BandFace& f, int index) { return f.id < index; });
        return it != faces.end() && it->id == id ? &*it : nullptr;
    }

    float circumference(float y) const {
        const auto [i, t] = interval(y);
        return std::lerp(lengths[i], lengths[i + 1], t);
    }
};

inline const std::array<BandChart, 5>& bandCharts(int body) {
    auto build = [](const Map& map) {
        const Limb trunk{{0, map.arms[0].root.y, map.pelvis.z}, map.pelvis, map.pelvis - Vector3{0, 0.1f, 0}};
        return std::array<BandChart, 5>{{{map, map.arms[0], BandChart::Arm},
                                         {map, map.arms[1], BandChart::Arm},
                                         {map, map.legs[0], BandChart::Leg},
                                         {map, map.legs[1], BandChart::Leg},
                                         {map, trunk, BandChart::Trunk}}};
    };
    if (body == 1) {
        static const auto male = build(surface(1));
        return male;
    }
    static const auto female = build(surface(2));
    return female;
}
} // namespace rpc::tattoos
