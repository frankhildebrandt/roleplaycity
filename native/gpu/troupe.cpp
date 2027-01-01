#include "troupe.hpp"

#include <algorithm>
#include <iterator>
#include <numeric>

namespace rpc::gpu {
namespace {
// Hair, skirts and things in a hand reach beyond the joints.
constexpr float margin = 0.45f, flesh = 0.22f;

// Most of the time goes into drawing the figures. Nobody misses single shadows behind the front rows of a crowd.
constexpr size_t crowd = 32;
} // namespace

void Troupe::clear() {
    figures.clear();
    spheres.clear();
    limbs.clear();
    costumes.clear();
    cast.clear();
}

void Troupe::enter(Pose& pose, const Matrix& model, Vector4 weights) {
    figures.push_back({{weights, pose.palette()}, costumes.size(), limbs.size()});
    const auto& joints = pose.transforms();
    Vector3 low{INFINITY, INFINITY, INFINITY}, high = low * -1;
    for (size_t i = 0; i < pose.size(); ++i) {
        const auto at = Vector3Transform(Vector3Transform(pose.pivot(i), joints[i]), model);
        low = Vector3Min(low, at);
        high = Vector3Max(high, at);
        limbs.push_back({at, flesh});
    }
    spheres.push_back(Sphere::around({low, high}));
    spheres.back().radius += margin;
}

std::span<const Sphere> Troupe::limbsOf(size_t figure) const {
    const size_t begin = figures[figure].limb;
    const size_t end = figure + 1 < figures.size() ? figures[figure + 1].limb : limbs.size();
    return std::span(limbs).subspan(begin, end - begin);
}

void Troupe::gather(Movers& movers) {
    cast.resize(figures.size());
    std::iota(cast.begin(), cast.end(), 0);
    if (cast.size() > crowd) {
        std::ranges::nth_element(cast, cast.begin() + crowd, {},
                                 [&](size_t i) { return Vector3LengthSqr(spheres[i].center); });
        cast.resize(crowd);
    }
    for (const size_t figure : cast) {
        movers.whole.push_back(spheres[figure]);
        std::ranges::copy(limbsOf(figure), std::back_inserter(movers.parts));
    }
}

// The sphere around a figure is so wide that it touches views in which no limb can be seen.
bool Troupe::shown(size_t figure, const Frustum& view) const {
    return view.contains(spheres[figure]) &&
           std::ranges::any_of(limbsOf(figure), [&](const Sphere& limb) { return view.contains(limb); });
}

void Troupe::draw(Recorder& recorder, const Frustum& view, const Sphere& lit) const {
    for (const size_t i : cast) {
        if (!lit.touches(spheres[i]) || !shown(i, view)) continue;
        recorder.pose(figures[i].palette);
        const size_t end = i + 1 < figures.size() ? figures[i + 1].costume : costumes.size();
        for (size_t j = figures[i].costume; j < end; ++j) {
            const auto& c = costumes[j];
            recorder.part(*c.mesh, c.transform, c.texture, c.kind, c.tint, c.detail, c.translucent, nullptr, c.fabric,
                          c.zones, c.lodFade, c.backing, c.solidShadow);
        }
    }
}
} // namespace rpc::gpu
