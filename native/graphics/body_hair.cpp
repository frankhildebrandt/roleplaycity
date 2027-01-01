#include "body_hair.hpp"
#include "body_shape.hpp"
#include "color.hpp"
#include "hair_forms.hpp"

#include <raymath.h>

#include <algorithm>
#include <cmath>
#include <random>
#include <stdexcept>

namespace rpc::hair {
namespace {
constexpr float reach = 0.09f;             // cloth farther away than this leaves hair alone
constexpr std::size_t budget = 65000;     // vertices of one figure
constexpr std::size_t chunk = 65000;       // vertices of one mesh
constexpr std::size_t distantShare = 3;    // one of so many tufts remains at a distance

Vector3 at(const std::vector<float>& data, std::size_t i) {
    return {data[3 * i], data[3 * i + 1], data[3 * i + 2]};
}

Vector3 blend(const std::vector<float>& data, const unsigned short* t, Vector3 k) {
    return at(data, t[0]) * k.x + at(data, t[1]) * k.y + at(data, t[2]) * k.z;
}

// Sort the triangles of all garments into cells once. A ray then only tests its close surroundings.
class Cloth {
  public:
    explicit Cloth(const std::vector<std::shared_ptr<const BodyShape>>& shapes) {
        for (const auto& shape : shapes) {
            if (!shape) continue;
            for (std::size_t i = 0; i + 2 < shape->indices.size(); i += 3) {
                const auto* t = &shape->indices[i];
                faces.push_back({at(shape->positions, t[0]), at(shape->positions, t[1]), at(shape->positions, t[2])});
            }
        }
        starts.assign(nx * ny * nz + 1, 0);
        each([&](std::size_t cell, std::uint32_t) { ++starts[cell + 1]; });
        for (std::size_t i = 1; i < starts.size(); ++i)
            starts[i] += starts[i - 1];
        entries.resize(starts.back());
        auto next = starts;
        each([&](std::size_t cell, std::uint32_t face) { entries[next[cell]++] = face; });
    }

    // Distance to the closest cloth in front of the skin, or anything above reach.
    float above(Vector3 from, Vector3 direction) const {
        float closest = 2 * reach;
        std::size_t last = starts.size();
        for (float t = 0; t < reach && t - size < closest; t += 0.5f * size) {
            const auto cell = index(from + direction * t);
            if (cell == last) continue;
            last = cell;
            for (auto i = starts[cell]; i < starts[cell + 1]; ++i)
                closest = std::min(closest, hit(faces[entries[i]], from, direction));
        }
        return closest;
    }

  private:
    using Face = std::array<Vector3, 3>;
    static constexpr float size = 0.03f;
    static constexpr int nx = 50, ny = 70, nz = 32;
    static constexpr Vector3 corner{-0.75f, -0.1f, -0.52f};

    static int slot(float value, float start, int count) {
        return std::clamp(static_cast<int>((value - start) / size), 0, count - 1);
    }

    static std::size_t cell(int x, int y, int z) { return static_cast<std::size_t>((x * ny + y) * nz + z); }

    static std::size_t index(Vector3 p) {
        return cell(slot(p.x, corner.x, nx), slot(p.y, corner.y, ny), slot(p.z, corner.z, nz));
    }

    template <class Visit> void each(Visit visit) const {
        for (std::uint32_t i = 0; i < faces.size(); ++i) {
            const auto& [a, b, c] = faces[i];
            const auto low = Vector3Min(Vector3Min(a, b), c), high = Vector3Max(Vector3Max(a, b), c);
            for (int x = slot(low.x, corner.x, nx); x <= slot(high.x, corner.x, nx); ++x)
                for (int y = slot(low.y, corner.y, ny); y <= slot(high.y, corner.y, ny); ++y)
                    for (int z = slot(low.z, corner.z, nz); z <= slot(high.z, corner.z, nz); ++z)
                        visit(cell(x, y, z), i);
        }
    }

    static float hit(const Face& face, Vector3 from, Vector3 direction) {
        const auto ab = face[1] - face[0], ac = face[2] - face[0];
        const auto p = Vector3CrossProduct(direction, ac);
        const float d = Vector3DotProduct(ab, p);
        if (std::abs(d) < 1e-12f) return 2 * reach;
        const auto s = from - face[0];
        const float u = Vector3DotProduct(s, p) / d;
        if (u < 0 || u > 1) return 2 * reach;
        const auto q = Vector3CrossProduct(s, ab);
        const float v = Vector3DotProduct(direction, q) / d, t = Vector3DotProduct(ac, q) / d;
        return v < 0 || u + v > 1 || t < 0 ? 2 * reach : t;
    }

    std::vector<Face> faces;
    std::vector<std::uint32_t> starts, entries;
};

struct Root {
    Vector3 place, normal, flow;
    std::array<float, 4> joints, weights;
};

struct Tuft {
    Root root;
    float length, width, lift, curl, rise;
    std::uint32_t color, seed;
};

// Repeatable numbers that belong to a place on the body. A new shirt must not comb the hair on the legs.
class Dice {
  public:
    explicit Dice(std::uint32_t seed) : state(seed * 2654435761u + 1013904223u) {}
    float operator()() {
        state ^= state << 13;
        state ^= state >> 17;
        state ^= state << 5;
        return static_cast<float>(state >> 8) / 16777216.0f;
    }
    std::uint32_t bits() const { return state; }

  private:
    std::uint32_t state;
};

std::uint32_t placeSeed(Vector3 p, int area) {
    const auto n = [](float v) { return static_cast<std::uint32_t>(static_cast<std::int32_t>(std::lround(v * 8000))); };
    const auto seed = (n(p.x) * 73856093u) ^ (n(p.y) * 19349663u) ^ (n(p.z) * 83492791u) ^ (std::uint32_t(area) * 7919u);
    return seed ? seed : 1;
}

// Keep the four strongest joints of a point inside a triangle.
void rig(const BodyShape& shape, const unsigned short* t, Vector3 k, Root& root) {
    std::array<std::pair<float, float>, 12> bones{};
    std::size_t count = 0;
    const float share[]{k.x, k.y, k.z};
    for (int corner = 0; corner < 3; ++corner) {
        for (int i = 0; i < 4; ++i) {
            const float weight = share[corner] * shape.weights[4 * t[corner] + i], joint = shape.joints[4 * t[corner] + i];
            if (weight <= 0) continue;
            auto known = std::find_if(bones.begin(), bones.begin() + count,
                                      [&](const auto& bone) { return bone.second == joint; });
            if (known == bones.begin() + count) ++count;
            known->first += weight;
            known->second = joint;
        }
    }
    std::sort(bones.begin(), bones.begin() + count, std::greater<>());
    const float sum = bones[0].first + bones[1].first + bones[2].first + bones[3].first;
    for (int i = 0; i < 4; ++i) {
        root.joints[i] = bones[i].second;
        root.weights[i] = sum > 0 ? bones[i].first / sum : i == 0;
    }
}

float turns(const Tuft& tuft) {
    return std::min(tuft.length / 0.030f, 2.5f) * tuft.curl;
}

// A full turn needs at least six pieces to look round.
int segments(const Tuft& tuft) {
    const int bends = tuft.length < 0.010f ? 1 : tuft.length < 0.026f ? 2 : tuft.length < 0.07f ? 4 : 7;
    return std::max(bends, static_cast<int>(std::ceil(6 * turns(tuft))));
}

// Tufts per square centimetre. Long hair overlaps and needs fewer roots.
float crowding(float length) {
    return std::clamp(0.80f / std::sqrt(length * 10.0f), 1.0f, 4.2f);
}

void sprout(const Skin& skin, const Cloth& cloth, const Body& body, const Growth& growth, std::vector<Tuft>& tufts) {
    const auto& shape = skin.shape;
    if (!shape || growth.form < 2 || growth.length <= 0) return;
    const bool trimmed = Body::trimmed(growth.area, growth.form);
    for (std::size_t i = 0; i + 2 < shape->indices.size(); i += 3) {
        const auto* t = &shape->indices[i];
        const auto a = at(shape->positions, t[0]), b = at(shape->positions, t[1]), c = at(shape->positions, t[2]);
        const float area = 0.5f * Vector3Length(Vector3CrossProduct(b - a, c - a)) * 1e4f;
        const auto centre = blend(shape->rest, t, {1 / 3.0f, 1 / 3.0f, 1 / 3.0f});
        if (!body.near(growth.area, centre)) continue;
        Dice dice(placeSeed(centre, static_cast<int>(growth.area)));
        const float expected = area * crowding(growth.length) * (trimmed ? 1.6f : 1.0f);
        for (int n = static_cast<int>(expected + dice()); n > 0; --n) {
            float u = dice(), v = dice();
            if (u + v > 1) {
                u = 1 - u;
                v = 1 - v;
            }
            const float chance = dice();
            const Vector3 k{1 - u - v, u, v};
            Tuft tuft{};
            auto& root = tuft.root;
            rig(*shape, t, k, root);
            root.normal = Vector3Normalize(blend(shape->normals, t, k));
            auto spot = body.spot(blend(shape->rest, t, k), root.normal, root.joints, root.weights);
            const float density = body.density(growth.area, growth.form, spot);
            if (chance >= density) continue;
            root.place = blend(shape->positions, t, k);
            if (root.place.y < skin.knit) continue;
            // Flatten hair under a sleeve or a hem and drop it where the cloth lies on the skin.
            // Only its ends may peek out of a cuff, because long hair would leave a sleeve that bends away.
            const float gap = cloth.above(root.place + root.normal * 0.0005f, root.normal), room = 0.75f * gap;
            if (room < 0.0035f) continue;
            root.flow = body.flow(growth.area, spot);
            const float swing = (dice() - 0.5f) * (trimmed ? 0.4f : 0.7f + 0.8f * growth.curl) * (1 + 2.5f * growth.mess);
            root.flow = Vector3RotateByAxisAngle(root.flow, root.normal, swing);
            // Hair gets shorter towards the edge of a pattern.
            tuft.length = growth.length * (0.60f + 0.55f * dice()) * (0.55f + 0.45f * std::min(1.0f, density * 1.6f));
            if (gap < reach) tuft.length = std::min(tuft.length, 0.03f);
            tuft.width = std::clamp(0.0014f + 0.080f * growth.length, 0.0017f, 0.0056f);
            if (trimmed) {
                spot = body.spot(spot.place + root.flow * tuft.length, root.normal, root.joints, root.weights);
                if (body.density(growth.area, growth.form, spot) < 0.3f) tuft.length = std::min(0.3f * tuft.length, 0.008f);
            }
            // Long hair lies on the skin by its own weight unless the character wants it to stand up.
            const float natural = std::min(0.30f * tuft.length, 0.0035f + 0.09f * tuft.length);
            const float rise = growth.lift * natural * (0.65f + 0.7f * dice());
            tuft.lift = std::min({rise + 0.0008f, 0.85f * tuft.length, room});
            tuft.rise = std::max(1.0f, growth.lift);
            tuft.curl = growth.curl;
            tuft.color = growth.color;
            tuft.seed = dice.bits();
            tufts.push_back(tuft);
        }
    }
}

// Let the root direction bend towards the ground, but never into the body.
Vector3 along(const Tuft& tuft, Vector3 side, float s, float phase) {
    const auto& [place, normal, flow, joints, weights] = tuft.root;
    Vector3 down{0, -1, 0};
    down = down - normal * std::min(0.0f, Vector3DotProduct(down, normal));
    const float hang = std::clamp((tuft.length - 0.02f) * 14.0f, 0.0f, 0.85f) * s / tuft.rise;
    auto p = place + normal * (0.0004f + tuft.lift * s * (1.7f - 0.7f * s));
    p = p + Vector3Lerp(flow, down, hang) * (tuft.length * s);
    const float radius = std::min(0.12f * tuft.length, 0.0075f) * tuft.curl * std::sqrt(s);
    const float angle = phase + 2 * PI * turns(tuft) * s;
    return p + side * (radius * std::cos(angle)) + normal * (std::min(radius, 0.5f * tuft.lift) * (1 + std::sin(angle)) * 0.5f);
}

Vector2 octahedral(Vector3 n) {
    const float sum = std::abs(n.x) + std::abs(n.y) + std::abs(n.z);
    Vector2 p{n.x / sum, n.y / sum};
    if (n.z >= 0) return p;
    return {(1 - std::abs(p.y)) * (p.x < 0 ? -1.0f : 1.0f), (1 - std::abs(p.x)) * (p.y < 0 ? -1.0f : 1.0f)};
}

// Both edges start on the middle line. The vertex shader moves them apart, square to the view.
void write(const Tuft& tuft, float widen, Tufts& out) {
    Dice dice(tuft.seed | 1u);
    const auto side = Vector3Normalize(Vector3CrossProduct(tuft.root.normal, tuft.root.flow));
    const float phase = 2 * PI * dice(), id = std::floor(dice() * 251.0f);
    const float light = 0.86f + 0.28f * dice();
    auto tone = color(tuft.color);
    const auto shade = [&](unsigned char n) { return static_cast<unsigned char>(std::min(255.0f, n * light)); };
    tone = {shade(tone.r), shade(tone.g), shade(tone.b), static_cast<unsigned char>(255 * (0.74f + 0.26f * dice()))};
    const int count = segments(tuft);
    for (int i = 0; i <= count; ++i) {
        const float s = static_cast<float>(i) / count;
        const auto p = along(tuft, side, s, phase);
        const auto before = along(tuft, side, std::max(0.0f, s - 0.04f), phase);
        const auto after = along(tuft, side, std::min(1.0f, s + 0.04f), phase);
        const auto tangent = octahedral(Vector3Normalize(after - before));
        for (const float edge : {-1.0f, 1.0f}) {
            out.positions.insert(out.positions.end(), {p.x, p.y, p.z});
            out.normals.insert(out.normals.end(), {tuft.root.normal.x, tuft.root.normal.y, tuft.root.normal.z});
            out.uv.insert(out.uv.end(), {edge * tuft.width * widen, id + 0.98f * s});
            out.tangents.insert(out.tangents.end(), {tangent.x, tangent.y});
            out.joints.insert(out.joints.end(), tuft.root.joints.begin(), tuft.root.joints.end());
            out.weights.insert(out.weights.end(), tuft.root.weights.begin(), tuft.root.weights.end());
            out.colors.push_back(tone);
        }
    }
}

std::unique_ptr<SkinMesh> weave(const std::vector<Tuft>& tufts, std::size_t first, std::size_t last, float widen) {
    Tufts out;
    std::vector<unsigned short> indices;
    for (auto i = first; i < last; ++i) {
        const auto base = static_cast<unsigned short>(out.size());
        write(tufts[i], widen, out);
        for (int n = 0; n < segments(tufts[i]); ++n) {
            const auto k = static_cast<unsigned short>(base + 2 * n);
            for (const int corner : {0, 1, 2, 2, 1, 3})
                indices.push_back(static_cast<unsigned short>(k + corner));
        }
    }
    return std::make_unique<SkinMesh>(std::move(out), std::move(indices));
}
} // namespace

std::vector<std::unique_ptr<SkinMesh>> grow(const Pose& pose, const std::vector<Skin>& skins,
                                            const std::vector<std::shared_ptr<const BodyShape>>& cloth,
                                            const std::vector<Growth>& growth) {
    const Body body(pose);
    const Cloth above(cloth);
    std::vector<Tuft> tufts;
    for (const auto& item : growth)
        for (const auto& skin : skins)
            sprout(skin, above, body, item, tufts);
    std::vector<std::unique_ptr<SkinMesh>> meshes;
    if (tufts.empty()) return meshes;
    // Any part of a shuffled list covers the figure evenly, both for the budget and at a distance.
    std::mt19937 random(41);
    for (std::size_t i = tufts.size() - 1; i > 0; --i)
        std::swap(tufts[i], tufts[random() % (i + 1)]);
    const auto vertices = [](const Tuft& tuft) { return static_cast<std::size_t>(2 * segments(tuft) + 2); };
    std::size_t total = 0, kept = 0;
    for (; kept < tufts.size() && total < budget; ++kept)
        total += vertices(tufts[kept]);
    const float widen = std::min(1.7f, static_cast<float>(tufts.size()) / kept);
    for (std::size_t first = 0, last = 0; first < kept; first = last) {
        for (std::size_t used = 0; last < kept && used + vertices(tufts[last]) <= chunk; ++last)
            used += vertices(tufts[last]);
        meshes.push_back(weave(tufts, first, last, widen));
    }
    const auto distant = (kept + distantShare - 1) / distantShare;
    // Twice the width is enough. Wider tufts would turn into spots on the skin.
    meshes.push_back(weave(tufts, 0, distant, 2 * widen));
    return meshes;
}
} // namespace rpc::hair
