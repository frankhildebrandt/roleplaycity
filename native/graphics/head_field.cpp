#include "head_field.hpp"

#include <algorithm>
#include <limits>

namespace rpc {
namespace {
constexpr float reach = 0.010f, margin = 0.090f, spacing = 0.024f, thinning = 0.011f;

float square(const Offset& a) { return a.x * a.x + a.y * a.y + a.z * a.z; }

// Favour the closest skin so that both lips and both sides of a fold keep their own movement.
float nearness(float distance, float blur) {
    const float n = distance + blur * blur;
    return 1e-12f / (n * n);
}

std::array<int, 3> floor(const std::array<float, 3>& at) {
    return {static_cast<int>(at[0]), static_cast<int>(at[1]), static_cast<int>(at[2])};
}
} // namespace

HeadField::Box::Box(const Offset& from, const Offset& to, float step) : low(from), cell(step) {
    const Offset span = to - from;
    size = {static_cast<int>(span.x / step) + 2, static_cast<int>(span.y / step) + 2,
            static_cast<int>(span.z / step) + 2};
}

// Clamp to the box, so that a point outside takes the value at the border.
std::array<float, 3> HeadField::Box::place(const Offset& p) const {
    const Offset at = (p - low) * (1 / cell);
    auto within = [&](float v, int i) { return std::clamp(v, 0.f, static_cast<float>(size[i]) - 1.001f); };
    return {within(at.x, 0), within(at.y, 1), within(at.z, 2)};
}

std::size_t HeadField::Box::index(int x, int y, int z) const {
    return static_cast<std::size_t>(z * size[1] + y) * size[0] + x;
}

HeadField::HeadField(std::span<const float> points, std::span<const float> moves) {
    constexpr float limit = std::numeric_limits<float>::max();
    neck = limit;
    for (std::size_t i = 0; i < moves.size(); i += 3)
        if (moves[i] != 0 || moves[i + 1] != 0 || moves[i + 2] != 0) neck = std::min(neck, points[i + 1]);
    std::vector<Sample> samples;
    Offset from{limit, limit, limit}, to = from * -1;
    for (std::size_t i = 0; i < points.size(); i += 3) {
        const Sample s{{points[i], points[i + 1], points[i + 2]}, {moves[i], moves[i + 1], moves[i + 2]}};
        // The shoulders start beside the collar. They never move with the face.
        if (s.point.y < neck - reach || std::abs(s.point.x) > 0.13f) continue;
        samples.push_back(s);
        from = {std::min(from.x, s.point.x), std::min(from.y, s.point.y), std::min(from.z, s.point.z)};
        to = {std::max(to.x, s.point.x), std::max(to.y, s.point.y), std::max(to.z, s.point.z)};
    }
    if (samples.empty()) return;
    const Offset room{margin, margin, margin}, rim{reach, reach, reach};
    fine = Box(from - rim, to + rim, reach);
    coarse = Box({from.x - room.x, from.y, from.z - room.z}, to + room, spacing);
    spread(samples);
    sort(std::move(samples));
}

// Bucket the skin into cells of one reach, stored one after another.
void HeadField::sort(std::vector<Sample> samples) {
    auto cell = [&](const Sample& s) {
        const auto [x, y, z] = floor(fine.place(s.point));
        return fine.index(x, y, z);
    };
    std::ranges::sort(samples, {}, cell);
    skin = std::move(samples);
    starts.assign(fine.cells() + 1, 0);
    for (const auto& s : skin) ++starts[cell(s) + 1];
    for (std::size_t i = 1; i < starts.size(); ++i) starts[i] += starts[i - 1];
}

// Average the dense face into even patches first. Every node then weighs all patches by distance.
void HeadField::spread(const std::vector<Sample>& samples) {
    const Box patches(coarse.low, coarse.low + Offset{static_cast<float>(coarse.size[0]), static_cast<float>(coarse.size[1]),
                                                static_cast<float>(coarse.size[2])} * coarse.cell, thinning);
    std::vector<std::pair<std::size_t, Sample>> order;
    order.reserve(samples.size());
    for (const auto& s : samples) {
        const auto [x, y, z] = floor(patches.place(s.point));
        order.emplace_back(patches.index(x, y, z), s);
    }
    std::ranges::sort(order, {}, [](const auto& entry) { return entry.first; });
    std::vector<Sample> even;
    for (std::size_t i = 0, end; i < order.size(); i = end) {
        Sample sum;
        for (end = i; end < order.size() && order[end].first == order[i].first; ++end)
            sum = {sum.point + order[end].second.point, sum.move + order[end].second.move};
        const float share = 1 / static_cast<float>(end - i);
        even.push_back({sum.point * share, sum.move * share});
    }
    nodes.reserve(coarse.cells());
    for (int z = 0; z < coarse.size[2]; ++z)
        for (int y = 0; y < coarse.size[1]; ++y)
            for (int x = 0; x < coarse.size[0]; ++x) {
                const Offset p = coarse.low + Offset{static_cast<float>(x), static_cast<float>(y),
                                                  static_cast<float>(z)} * coarse.cell;
                Offset sum;
                float total = 0;
                for (const auto& s : even) {
                    const float weight = nearness(square(s.point - p), 0.006f);
                    sum = sum + s.move * weight;
                    total += weight;
                }
                nodes.push_back(sum * (1 / total));
            }
}

Offset HeadField::lattice(const Offset& p) const {
    const auto at = coarse.place(p);
    const auto i = floor(at);
    Offset sum;
    for (int corner = 0; corner < 8; ++corner) {
        const int x = corner & 1, y = corner >> 1 & 1, z = corner >> 2;
        const float fx = at[0] - i[0], fy = at[1] - i[1], fz = at[2] - i[2];
        const float weight = (x ? fx : 1 - fx) * (y ? fy : 1 - fy) * (z ? fz : 1 - fz);
        sum = sum + nodes[coarse.index(i[0] + x, i[1] + y, i[2] + z)] * weight;
    }
    // Hair on the shoulders and the back hangs below the last moving skin.
    const float t = std::clamp((p.y - neck + 0.030f) / 0.060f, 0.f, 1.f);
    return sum * ((3 - 2 * t) * t * t);
}

Offset HeadField::at(const Offset& p) const {
    if (skin.empty() || p.y < neck - 0.030f) return {};
    float total = nearness(0.007f * 0.007f, 0.0015f);
    Offset sum = lattice(p) * total;
    const Offset q = (p - fine.low) * (1 / fine.cell);
    if (q.x < 0 || q.y < 0 || q.z < 0 || q.x >= fine.size[0] || q.y >= fine.size[1] || q.z >= fine.size[2])
        return sum * (1 / total);
    const auto [cx, cy, cz] = floor({q.x, q.y, q.z});
    for (int z = std::max(cz - 1, 0); z <= std::min(cz + 1, fine.size[2] - 1); ++z)
        for (int y = std::max(cy - 1, 0); y <= std::min(cy + 1, fine.size[1] - 1); ++y) {
            const auto first = starts[fine.index(std::max(cx - 1, 0), y, z)];
            const auto last = starts[fine.index(std::min(cx + 1, fine.size[0] - 1), y, z) + 1];
            for (auto i = first; i < last; ++i) {
                const float distance = square(skin[i].point - p);
                if (distance >= reach * reach) continue;
                const float edge = 1 - distance / (reach * reach);
                const float weight = edge * edge * nearness(distance, 0.0015f);
                sum = sum + skin[i].move * weight;
                total += weight;
            }
        }
    return sum * (1 / total);
}
} // namespace rpc
