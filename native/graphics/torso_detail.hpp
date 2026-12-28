#pragma once

#include "torso_shape.hpp"

#include <array>
#include <cstdint>
#include <functional>
#include <stdexcept>
#include <unordered_map>
#include <utility>

namespace rpc {

// Halve edges until cloth and skin follow the field and its shade, even where the source mesh is too coarse.
// Each decision depends on the two ends of an edge alone, which keeps the seams between separate parts closed.
class TorsoDetail {
  public:
    TorsoDetail(std::vector<float>& positions, std::vector<std::uint16_t>& indices, const TorsoField& field)
        : points(positions), field(field) {
        for (std::size_t i = 0; i < positions.size() / 3; ++i)
            samples.push_back(sample(point(i)));
        std::vector<Index> open;
        open.swap(indices);
        for (int pass = 0; pass < passes; ++pass) {
            for (std::size_t i = 0; i + 2 < open.size(); i += 3)
                if (!split(&open[i])) indices.insert(indices.end(), {open[i], open[i + 1], open[i + 2]});
            open.clear();
            open.swap(pieces);
        }
        indices.insert(indices.end(), open.begin(), open.end());
    }

    // Light at every vertex, including the new ones.
    std::vector<float> light() const {
        std::vector<float> values;
        for (const Sample& s : samples)
            values.push_back(s.light);
        return values;
    }

    // Add the average of both ends for every new vertex.
    void extend(std::vector<float>& data, std::size_t width) const {
        if (data.empty()) return;
        data.reserve(data.size() + ends.size() * width);
        for (const auto& [a, b] : ends)
            for (std::size_t i = 0; i < width; ++i)
                data.push_back(0.5f * (data[a * width + i] + data[b * width + i]));
    }

    // Merge the influences of both ends and keep the four strongest in a reproducible order.
    void rig(std::vector<float>& joints, std::vector<float>& weights) const {
        for (const auto& [a, b] : ends) {
            std::array<std::pair<float, float>, 8> bones{};
            std::size_t count = 0;
            for (std::size_t i = 0; i < bones.size(); ++i) {
                const std::size_t source = 4 * (i < 4 ? a : b) + i % 4;
                const auto known = std::find_if(bones.begin(), bones.begin() + count,
                                                [&](const auto& bone) { return bone.second == joints[source]; });
                known->first += 0.5f * weights[source];
                known->second = joints[source];
                if (known == bones.begin() + count) ++count;
            }
            std::sort(bones.begin(), bones.begin() + count, std::greater<>());
            const float sum = bones[0].first + bones[1].first + bones[2].first + bones[3].first;
            for (std::size_t i = 0; i < 4; ++i) {
                joints.push_back(bones[i].second);
                weights.push_back(bones[i].first / sum);
            }
        }
    }

  private:
    using Index = std::uint16_t;

    struct Sample {
        Offset move;
        float light;
    };

    Sample sample(const Offset& p) const { return {field.at(p), field.light(p)}; }
    Offset point(std::size_t i) const { return {points[3 * i], points[3 * i + 1], points[3 * i + 2]}; }
    Offset centre(Index a, Index b) const { return (point(a) + point(b)) * 0.5f; }

    static float square(const Offset& o) { return o.x * o.x + o.y * o.y + o.z * o.z; }

    // Squared length of an edge whose middle clearly misses the field or its shade, otherwise zero.
    float bend(Index a, Index b) const {
        const Sample middle = sample(centre(a, b)), &p = samples[a], &q = samples[b];
        const bool curved = square(middle.move - (p.move + q.move) * 0.5f) > gap * gap;
        const bool shaded = std::abs(middle.light - (p.light + q.light) * 0.5f) > contrast;
        return curved || shaded ? square(point(a) - point(b)) : 0;
    }

    // Neighbours share the new vertex of their common edge.
    Index middle(Index a, Index b) {
        const auto [entry, added] = middles.try_emplace(std::uint32_t{std::min(a, b)} << 16 | std::max(a, b));
        if (added) {
            if (samples.size() >= 65535) throw std::runtime_error("Too many vertices in torso mesh");
            const Offset p = centre(a, b);
            entry->second = static_cast<Index>(samples.size());
            ends.push_back({a, b});
            points.insert(points.end(), {p.x, p.y, p.z});
            samples.push_back(sample(p));
        }
        return entry->second;
    }

    // Cut a triangle once at the middle of each bent edge, starting with the longest.
    bool split(const Index* v) {
        const std::array<float, 3> bends{bend(v[0], v[1]), bend(v[1], v[2]), bend(v[2], v[0])};
        const auto i = std::max_element(bends.begin(), bends.end()) - bends.begin();
        if (bends[i] == 0) return false;
        const Index a = v[i], b = v[(i + 1) % 3], c = v[(i + 2) % 3], m = middle(a, b);
        halve(m, b, c, bends[(i + 1) % 3] > 0);
        halve(m, c, a, bends[(i + 2) % 3] > 0);
        return true;
    }

    void halve(Index tip, Index a, Index b, bool bent) {
        if (bent) {
            const Index m = middle(a, b);
            pieces.insert(pieces.end(), {tip, a, m, tip, m, b});
        } else {
            pieces.insert(pieces.end(), {tip, a, b});
        }
    }

    // Largest unnoticed step in metres and in light. The fixed number of passes always comes to an end.
    static constexpr float gap = 0.0003f, contrast = 0.04f;
    static constexpr int passes = 3;
    std::vector<float>& points;
    const TorsoField& field;
    std::vector<Sample> samples;
    std::vector<Index> pieces;
    std::vector<std::pair<Index, Index>> ends;
    std::unordered_map<std::uint32_t, Index> middles;
};
} // namespace rpc
