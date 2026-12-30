#include "applique.hpp"

#include <raymath.h>

#include <algorithm>
#include <cmath>
#include <functional>
#include <numeric>
#include <optional>
#include <stdexcept>
#include <tuple>
#include <unordered_map>
#include <utility>

namespace {
using Index = std::uint16_t;

Vector3 point(const std::vector<float>& data, std::size_t i) {
    return {data[3 * i], data[3 * i + 1], data[3 * i + 2]};
}

// Corners at one place belong together even where the texture or the normal has a seam.
std::vector<std::size_t> weld(const std::vector<float>& positions) {
    std::unordered_map<std::uint64_t, std::size_t> first;
    std::vector<std::size_t> same(positions.size() / 3);
    for (std::size_t i = 0; i < same.size(); ++i) {
        std::uint64_t key = 0;
        for (int axis = 0; axis < 3; ++axis)
            key = key << 21 | (static_cast<std::uint64_t>(std::llround(positions[3 * i + axis] * 1e5f) + 0x100000) & 0x1fffff);
        same[i] = first.try_emplace(key, i).first->second;
    }
    return same;
}

// The connected piece of cloth behind every vertex.
std::vector<std::size_t> pieces(const std::vector<float>& positions, const std::vector<Index>& indices) {
    auto parent = weld(positions);
    const auto root = [&](std::size_t i) {
        while (parent[i] != i)
            i = parent[i] = parent[parent[i]];
        return i;
    };
    for (std::size_t i = 0; i < indices.size(); i += 3)
        for (int corner : {1, 2})
            parent[root(indices[i + corner])] = root(indices[i]);
    for (std::size_t i = 0; i < parent.size(); ++i)
        parent[i] = root(i);
    return parent;
}

struct Bounds {
    Vector3 low{9, 9, 9}, high{-9, -9, -9};
    void add(Vector3 p) {
        low = Vector3Min(low, p);
        high = Vector3Max(high, p);
    }
    Vector3 centre() const { return Vector3Scale(Vector3Add(low, high), 0.5f); }
    bool within(const rpc::AppliquePlace& place) const {
        constexpr float largest = 0.30f;
        const auto c = centre();
        return high.x - low.x < largest && high.y - low.y < largest && (c.z > -0.02f) == place.back &&
               CheckCollisionPointRec({c.x, c.y}, place.cleared);
    }
};

// Where a line along the view axis meets the cloth: three corners and their shares.
struct Contact {
    std::array<Index, 3> corner{};
    std::array<float, 3> share{};
    float depth = -9;
};

class Cloth {
    rpc::ClothStreams data;
    bool back;
    std::vector<Index> near;

  public:
    Cloth(rpc::ClothStreams streams, bool back) : data(streams), back(back) {
        for (std::size_t i = 0; i < data.indices.size(); i += 3) {
            const auto* corner = &data.indices[i];
            const float z = point(data.positions, corner[0]).z;
            if ((z > -0.02f) == back) near.insert(near.end(), corner, corner + 3);
        }
    }

    // Find the outermost cloth, as somebody looking at the figure would see it.
    std::optional<Contact> at(Vector2 p) const { return at(p, data.positions); }

    // Follow a point of the sewn garment to where the figure carries it now.
    Vector2 carried(Vector2 p, const std::vector<float>& sewn) const {
        const auto contact = at(p, sewn);
        if (!contact) return p;
        Vector3 sum{};
        for (int c = 0; c < 3; ++c)
            sum = Vector3Add(sum, Vector3Scale(point(data.positions, contact->corner[c]), contact->share[c]));
        return {sum.x, sum.y};
    }

    // The open front ends at another distance from the middle on every height.
    float edge(float side, float y) const {
        constexpr float step = 0.002f, limit = 0.14f;
        for (float x = 0; x < limit; x += step)
            if (at({side * x, y})) return x;
        return limit;
    }

    // Copy one vertex from the cloth below and raise it. Its own normal follows once the patch is complete.
    Index raise(const Contact& contact, float lift, int role) {
        const auto count = data.positions.size() / 3;
        if (count >= 65535) throw std::runtime_error("Too many vertices in garment");
        const auto blend = [&](std::vector<float>& stream, std::size_t width) {
            if (stream.empty()) return;
            for (std::size_t i = 0; i < width; ++i) {
                float value = 0;
                for (int c = 0; c < 3; ++c)
                    value += contact.share[c] * stream[contact.corner[c] * width + i];
                stream.push_back(value);
            }
        };
        for (auto* stream : {&data.positions, &data.normals, &data.mask})
            blend(*stream, 3);
        for (auto* stream : {&data.uv, &data.secondary})
            blend(*stream, 2);
        blend(data.light, 1);
        for (auto& delta : data.deltas)
            blend(delta, 3);
        bones(contact);
        const auto normal = Vector3Normalize(point(data.normals, count));
        const auto raised = Vector3Add(point(data.positions, count), Vector3Scale(normal, lift));
        std::copy_n(&raised.x, 3, &data.positions[3 * count]);
        data.secondary[2 * count] = static_cast<float>(role);
        data.secondary[2 * count + 1] = 0;
        return static_cast<Index>(count);
    }

    void triangle(Index a, Index b, Index c) {
        const auto pa = point(data.positions, a), pb = point(data.positions, b), pc = point(data.positions, c);
        const auto face = Vector3CrossProduct(Vector3Subtract(pb, pa), Vector3Subtract(pc, pa));
        if (Vector3DotProduct(face, point(data.normals, a)) < 0) std::swap(b, c);
        data.indices.insert(data.indices.end(), {a, b, c});
    }

    // Average the faces of the finished patch, so its rounded rim catches the light.
    void shade(Index first, std::size_t firstIndex) {
        std::vector<Vector3> sums(data.positions.size() / 3 - first);
        for (std::size_t i = firstIndex; i < data.indices.size(); i += 3) {
            const auto* corner = &data.indices[i];
            const auto a = point(data.positions, corner[0]);
            const auto face = Vector3CrossProduct(Vector3Subtract(point(data.positions, corner[1]), a),
                                                  Vector3Subtract(point(data.positions, corner[2]), a));
            for (int c = 0; c < 3; ++c)
                sums[corner[c] - first] = Vector3Add(sums[corner[c] - first], face);
        }
        for (std::size_t i = 0; i < sums.size(); ++i) {
            if (Vector3Length(sums[i]) < 1e-12f) continue;
            const auto normal = Vector3Normalize(sums[i]);
            std::copy_n(&normal.x, 3, &data.normals[3 * (first + i)]);
        }
    }

    std::size_t vertices() const { return data.positions.size() / 3; }
    std::size_t corners() const { return data.indices.size(); }

  private:
    std::optional<Contact> at(Vector2 p, const std::vector<float>& positions) const {
        Contact best;
        for (std::size_t i = 0; i < near.size(); i += 3) {
            const auto a = point(positions, near[i]), b = point(positions, near[i + 1]), c = point(positions, near[i + 2]);
            const float area = (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x);
            if (std::abs(area) < 1e-9f) continue;
            const float v = ((p.x - a.x) * (c.y - a.y) - (p.y - a.y) * (c.x - a.x)) / area;
            const float w = ((p.y - a.y) * (b.x - a.x) - (p.x - a.x) * (b.y - a.y)) / area;
            if (v < -1e-4f || w < -1e-4f || v + w > 1.0001f) continue;
            const float z = (1 - v - w) * a.z + v * b.z + w * c.z, depth = back ? z : -z;
            if (depth > best.depth) best = {{near[i], near[i + 1], near[i + 2]}, {1 - v - w, v, w}, depth};
        }
        return best.depth > -9 ? std::optional(best) : std::nullopt;
    }

    // Merge the influences of three corners and keep the four strongest.
    void bones(const Contact& contact) {
        std::array<std::pair<float, float>, 12> found{};
        std::size_t count = 0;
        for (int c = 0; c < 3; ++c) {
            for (std::size_t i = 4 * contact.corner[c]; i < 4 * contact.corner[c] + 4u; ++i) {
                const auto known = std::find_if(found.begin(), found.begin() + count,
                                                [&](const auto& bone) { return bone.second == data.joints[i]; });
                known->first += contact.share[c] * data.weights[i];
                known->second = data.joints[i];
                if (known == found.begin() + count) ++count;
            }
        }
        std::sort(found.begin(), found.begin() + count, std::greater<>());
        const float sum = found[0].first + found[1].first + found[2].first + found[3].first;
        for (int i = 0; i < 4; ++i) {
            data.joints.push_back(found[i].second);
            data.weights.push_back(found[i].first / sum);
        }
    }
};

constexpr float stride = 0.011f;

// Insert points until no step is longer than the folds of the cloth below.
std::pair<std::vector<Vector2>, std::vector<Vector2>> refine(const rpc::AppliquePatch& patch) {
    std::pair<std::vector<Vector2>, std::vector<Vector2>> rows;
    for (std::size_t i = 0; i + 1 < patch.left.size(); ++i) {
        const float span = std::max(Vector2Distance(patch.left[i], patch.left[i + 1]),
                                    Vector2Distance(patch.right[i], patch.right[i + 1]));
        const int steps = std::max(1, static_cast<int>(std::ceil(span / stride)));
        for (int s = 0; s < steps; ++s) {
            const float t = static_cast<float>(s) / steps;
            rows.first.push_back(Vector2Lerp(patch.left[i], patch.left[i + 1], t));
            rows.second.push_back(Vector2Lerp(patch.right[i], patch.right[i + 1], t));
        }
    }
    rows.first.push_back(patch.left.back());
    rows.second.push_back(patch.right.back());
    return rows;
}

// Sew one patch down along its rim and let the inside stand off the cloth.
void sew(Cloth& cloth, const rpc::AppliquePatch& patch, const std::function<Vector2(Vector2)>& place) {
    const auto [left, right] = refine(patch);
    float width = 0;
    for (std::size_t i = 0; i < left.size(); ++i)
        width = std::max(width, Vector2Distance(left[i], right[i]));
    const int inner = std::max(1, static_cast<int>(std::ceil(width / stride))), columns = inner + 3;
    const int rows = static_cast<int>(left.size()) + 2;
    constexpr float sunk = -0.0006f;
    std::vector<std::optional<Index>> grid;
    const auto first = static_cast<Index>(cloth.vertices());
    const auto firstIndex = cloth.corners();
    for (int r = 0; r < rows; ++r) {
        const auto row = static_cast<std::size_t>(std::clamp(r - 1, 0, rows - 3));
        for (int c = 0; c < columns; ++c) {
            const float t = static_cast<float>(std::clamp(c - 1, 0, inner)) / inner;
            const bool rim = r == 0 || r == rows - 1 || c == 0 || c == columns - 1;
            const auto contact = cloth.at(place(Vector2Lerp(left[row], right[row], t)));
            grid.push_back(contact ? std::optional(cloth.raise(*contact, rim ? sunk : patch.lift, patch.role))
                                   : std::nullopt);
        }
    }
    for (int r = 0; r + 1 < rows; ++r) {
        for (int c = 0; c + 1 < columns; ++c) {
            const auto a = grid[r * columns + c], b = grid[r * columns + c + 1], d = grid[(r + 1) * columns + c],
                       e = grid[(r + 1) * columns + c + 1];
            if (!a || !b || !d || !e) continue;
            cloth.triangle(*a, *b, *e);
            cloth.triangle(*a, *e, *d);
        }
    }
    cloth.shade(first, firstIndex);
}

void lay(Cloth& cloth, const std::vector<float>& sewn, const rpc::AppliquePlace& place) {
    const auto origin = place.edge ? place.origin : cloth.carried(place.origin, sewn);
    for (const auto& patch : place.patches) {
        if (!place.edge) {
            sew(cloth, patch, [&](Vector2 p) { return Vector2Add(origin, p); });
            continue;
        }
        for (float side : {-1.0f, 1.0f})
            sew(cloth, patch, [&, side](Vector2 p) {
                const float y = origin.y + p.y;
                return Vector2{side * (cloth.edge(side, y) + p.x), y};
            });
    }
}
} // namespace

void rpc::clearAppliques(const std::vector<float>& positions, std::vector<Index>& indices, const Appliques& places) {
    const auto clears = [](const AppliquePlace& place) { return place.cleared.width > 0; };
    if (std::none_of(places.begin(), places.end(), clears)) return;
    const auto piece = pieces(positions, indices);
    std::unordered_map<std::size_t, Bounds> bounds;
    for (std::size_t i = 0; i < piece.size(); ++i)
        bounds[piece[i]].add(point(positions, i));
    std::vector<Index> kept;
    for (std::size_t i = 0; i < indices.size(); i += 3) {
        const auto& box = bounds[piece[indices[i]]];
        if (std::none_of(places.begin(), places.end(), [&](const auto& place) { return clears(place) && box.within(place); }))
            kept.insert(kept.end(), {indices[i], indices[i + 1], indices[i + 2]});
    }
    indices = std::move(kept);
}

void rpc::layAppliques(ClothStreams cloth, const std::vector<float>& sewn, const Appliques& places) {
    if (places.empty() || cloth.secondary.empty()) return;
    // Read the bare garment for every place. Patches never rest on one another, their lift keeps them apart.
    std::array<Cloth, 2> sides{Cloth(cloth, false), Cloth(cloth, true)};
    for (const auto& place : places)
        lay(sides[place.back], sewn, place);
}
