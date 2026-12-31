#include "lawn_patches.hpp"

#include <algorithm>
#include <cmath>
#include <optional>

namespace rpc {
namespace {
constexpr int steps = 18, most = int(LawnPatches::spread.x * LawnPatches::size * LawnPatches::size);
constexpr int vertices = int(LawnPatches::size / LawnTiles::spacing);
constexpr float tallest = 0.8f; // metres that a blade with its flower rises above the ground

// The number of blades in a batch. Every step has about a third less than the one before.
int bladesIn(int step) { return int(std::ceil(most * std::exp2(-0.5f * step))); }

// The step with just enough blades for a patch at this distance, see ownReach() in grass.vs.
int stepAt(float distance) {
    constexpr auto spread = LawnPatches::spread;
    const float wanted = spread.z * (std::pow(spread.y / std::max(distance, 0.1f), spread.w) - 1);
    const float share = wanted / spread.x;
    return share >= 1 ? 0 : std::min(int(-2 * std::log2(std::max(share, 1e-6f))), steps - 1);
}

// The lowest and highest ground of a patch, nothing where it is bare. Blades need more than half the cover.
std::optional<Vector2> heights(const LawnTiles& ground, int column, int row) {
    Vector2 range{INFINITY, -INFINITY};
    bool grown = false;
    for (int i = 0; i <= vertices; ++i)
        for (int j = 0; j <= vertices; ++j) {
            const int x = column * vertices + j + LawnTiles::side / 2, z = row * vertices + i + LawnTiles::side / 2;
            const auto* sample = ground.at(x, z);
            if (!sample) continue;
            grown = grown || std::abs(sample->y) > 0.5f;
            range = {std::min(range.x, sample->x), std::max(range.y, sample->x)};
        }
    return grown ? std::optional(range) : std::nullopt;
}

// Whether a ball reaches into the pyramid of view. Its place is relative to the origin of the frame.
bool visible(const float* clip, Vector3 middle, float radius) {
    const auto inside = [&](int axis, float sign) {
        const auto side = [&](int column) { return clip[4 * column + 3] + sign * clip[4 * column + axis]; };
        const Vector3 normal{side(0), side(1), side(2)};
        return Vector3DotProduct(normal, middle) + side(3) > -radius * Vector3Length(normal);
    };
    return inside(0, 1) && inside(0, -1) && inside(1, 1) && inside(1, -1);
}
} // namespace

std::span<const LawnPatches::Batch> LawnPatches::gather(const LawnTiles& ground, const Frame& frame) {
    batches.resize(steps);
    for (int step = 0; step < steps; ++step) {
        batches[step].blades = bladesIn(step);
        batches[step].patches.clear();
    }
    const auto [x, y, z] = frame.eye;
    const int middle = int(std::floor(x / size)), centre = int(std::floor(z / size));
    const int around = int(std::ceil(spread.y / size));
    for (int row = centre - around; row <= centre + around; ++row)
        for (int column = middle - around; column <= middle + around; ++column) {
            const float left = column * size, top = row * size;
            const float distance = std::hypot(x - std::clamp(x, left, left + size), z - std::clamp(z, top, top + size));
            if (distance >= spread.y) continue;
            const auto range = heights(ground, column, row);
            if (!range) continue;
            const float half = (range->y - range->x + tallest) / 2, radius = std::hypot(size * 0.75f, half);
            const Vector3 place{left + size / 2 - frame.origin.x, range->x + half - frame.origin.y,
                                top + size / 2 - frame.origin.z};
            if (visible(frame.viewProjection.v, place, radius))
                batches[stepAt(distance)].patches.push_back({float(column), float(row), 0, 0});
        }
    return batches;
}
} // namespace rpc
