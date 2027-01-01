#include "lamps.hpp"

#include <algorithm>
#include <cmath>

namespace {
// Rooms fade out where their walls have long hidden the light. Street lamps stay visible for miles.
constexpr float roomFade = 85, roomLimit = 110;

// Multiples of the radius that the game assigns to a lamp.
constexpr float closed = 1.0f, furnished = 1.9f, outside = 2.7f, core = 0.35f, thrown = 0.3f;

// The visible cone below a street lamp ends about where it meets the pavement.
constexpr float coneReach = 0.5f, coneEdge = 0.77f;

// A lamp up to one metre from a tube of about the same colour is its light, one beyond three metres is not.
constexpr float besides = 1, farAway = 9, alike = 0.93f;

// Walls and ceilings throw the light of a room back at it.
constexpr float bounce = 1.6f;

float smoothstep(float from, float to, float value) {
    const float t = std::clamp((value - from) / (to - from), 0.0f, 1.0f);
    return t * t * (3 - 2 * t);
}

bool open(const rpc::Lamp& lamp) {
    return lamp.mount == rpc::Mount::open;
}

// Without its shadow cube a lamp must not reach through the walls of its room.
float reachOf(const rpc::Lamp& lamp, float shade) {
    return lamp.radius * (open(lamp) ? outside : Lerp(closed, furnished, shade));
}

float distanceTo(const rpc::Lamp& lamp, Vector3 viewer) {
    return Vector3Distance(lamp.position, viewer);
}

rpc::Spots::Caster caster(const rpc::Lamp& lamp) {
    return {lamp.position, lamp.radius, *lamp.cone};
}

rpc::LampSphere sphere(const rpc::Lamp& lamp) {
    const float power = Vector3Length(lamp.light);
    if (!lamp.cone) return {lamp.position, reachOf(lamp, 1), power};
    const float middle = lamp.cone->middle(lamp.radius);
    return {lamp.position + lamp.cone->axis * middle, middle, power, rpc::LampSphere::Beam{lamp.position, *lamp.cone}};
}

bool sameFixture(const rpc::Lamp& a, const rpc::Lamp& b) {
    return a.radius == b.radius && a.mount == b.mount && Vector3DistanceSqr(a.position, b.position) < 0.0001f;
}

// Faint cones only take what the others leave.
bool faint(const rpc::Lamp& lamp) { return lamp.cone && lamp.cone->faint; }
} // namespace

namespace rpc {
Vector3 Lamps::color(uint32_t rgb, const std::optional<Cone>& cone) {
    const auto light = linear(rpc::color(rgb));
    return cone && cone->faint ? light : adapted(light);
}

#ifdef RPC_GPU
Lamps::Lamps() : buffers(blockBytes(), grid.lists()) {}
#else
Lamps::Lamps() {
    glGenBuffers(1, &buffer);
    glBindBuffer(GL_UNIFORM_BUFFER, buffer);
    glBufferData(GL_UNIFORM_BUFFER, sizeof(Block), &block, GL_DYNAMIC_DRAW);
    glBindBufferBase(GL_UNIFORM_BUFFER, lampSlot, buffer);
}
#endif

void Lamps::publish(Vector3 viewer, const Movers& movers) {
    if (submitted.empty() && known.empty()) return slabs.clear();
    const auto first = std::stable_partition(submitted.begin(), submitted.end(),
                                             [](const Lamp& lamp) { return lamp.mount != Mount::moving; });
    still = size_t(first - submitted.begin());
    const bool changed = rearranged(viewer);
    if (changed) arrange(viewer);
    order.resize(assigned.size());
    const bool moved = grid.move(choose(still, submitted.size(), mobile, viewer));
    cubes.advance();
    block.grid = grid.corners();
    if (order.empty()) block.grid[0].w = 0;
    for (size_t i = 0; i < order.size(); ++i)
        block.lamps[i] = entry(submitted[order[i]], i < assigned.size() ? assigned[i] : -1, viewer);
    aim(viewer);
    cast(movers, viewer);
    const auto size = offsetof(Block, lamps) + order.size() * sizeof(Entry);
    const bool uploadGrid = changed || moved;
#ifdef RPC_GPU
    buffers.publish(blockBytes().first(size), uploadGrid ? grid.lists() : std::span<const std::byte>{});
#else
    if (uploadGrid) grid.publish();
    glBindBuffer(GL_UNIFORM_BUFFER, buffer);
    glBufferSubData(GL_UNIFORM_BUFFER, 0, static_cast<GLsizeiptr>(size), &block);
    glBindBuffer(GL_UNIFORM_BUFFER, 0);
#endif
    known.swap(submitted);
    knownStill = still;
    submitted.clear();
    slabs.clear();
}

// The published lamps are sorted by distance, so the first ones are the nearest. Many of them are out of view.
void Lamps::castBeams(Beams& beams) const {
    size_t left = 4 * Beams::limit;
    for (size_t i = 0; i < order.size() && left; ++i) {
        const auto& lamp = known[order[i]];
        if (!open(lamp)) continue;
        beams.add({lamp.position, coneReach * lamp.radius, {0, -1, 0}, coneEdge, lamp.light, 0});
        --left;
    }
}

float Lamps::stands(Vector3 place, Vector3 light) const {
    const auto tone = Vector3Normalize(light);
    float nearest = farAway;
    for (const auto& lamp : known) {
        const float distance = Vector3DistanceSqr(lamp.position, place);
        if (distance >= nearest || lamp.mount == Mount::moving) continue;
        if (Vector3DotProduct(Vector3Normalize(vivid(lamp.light)), tone) > alike) nearest = distance;
    }
    return 1 - smoothstep(besides, std::sqrt(farAway), std::sqrt(nearest));
}

float Lamps::reach(int place) const {
    const auto lamp = cubes.place(place).lamp;
    const auto it = std::find_if(known.begin(), known.end(), [&](const Lamp& other) {
        return Vector3DistanceSqr(other.position, lamp) < 0.0001f;
    });
    return it == known.end() ? 0 : reachOf(*it, 1);
}

// Brightness changes every frame at dusk. Only other fixtures, other shadows or some steps need a new selection.
bool Lamps::rearranged(Vector3 viewer) const {
    return Vector3DistanceSqr(viewer, anchor) > 64 || still != knownStill || switches != cubes.switches() ||
           !std::equal(submitted.begin(), submitted.begin() + still, known.begin(), sameFixture);
}

// Append the nearest lamps of a range to the order, faint ones after all others.
std::vector<LampSphere> Lamps::choose(size_t from, size_t to, size_t count, Vector3 viewer) {
    std::vector<size_t> found;
    for (size_t i = from; i < to; ++i)
        if (open(submitted[i]) || distanceTo(submitted[i], viewer) <= roomLimit + 8) found.push_back(i);
    const auto rank = [&](size_t i) { return std::pair{faint(submitted[i]), distanceTo(submitted[i], viewer)}; };
    std::stable_sort(found.begin(), found.end(), [&](size_t a, size_t b) { return rank(a) < rank(b); });
    if (found.size() > count) found.resize(count);
    std::vector<LampSphere> spheres;
    for (const auto i : found) spheres.push_back(sphere(submitted[i]));
    order.insert(order.end(), found.begin(), found.end());
    return spheres;
}

void Lamps::arrange(Vector3 viewer) {
    anchor = viewer;
    switches = cubes.switches();
    order.clear();
    auto spheres = choose(0, still, limit - mobile, viewer);
    std::vector<Vector3> fixed;
    for (const auto i : order) fixed.push_back(submitted[i].position);
    cubes.assign(fixed);
    assigned.clear();
    for (const auto i : order)
        assigned.push_back(cubes.find(submitted[i].position).value_or(-1));
    for (size_t i = 0; i < spheres.size(); ++i)
        if (assigned[i] >= 0) spheres[i].shadowFrom = LampShadows::nearClip;
    grid.rebuild(viewer, std::move(spheres), slabs);
}

// The nearest cones come first, faint ones after all others. A lamp names its cone below the number for
// none.
void Lamps::aim(Vector3 viewer) {
    std::vector<size_t> aimed;
    for (size_t i = 0; i < order.size(); ++i)
        if (submitted[order[i]].cone) aimed.push_back(i);
    const auto away = [&](size_t i) { return Spots::distance(caster(submitted[order[i]]), viewer); };
    const auto rank = [&](size_t i) { return std::pair{faint(submitted[order[i]]), away(i)}; };
    std::stable_sort(aimed.begin(), aimed.end(), [&](size_t a, size_t b) { return rank(a) < rank(b); });
    cones.clear();
    const bool crowded = aimed.size() > Spots::pictures && !faint(submitted[order[aimed[Spots::pictures]]]);
    const float next = crowded ? away(aimed[Spots::pictures]) : INFINITY;
    for (const auto i : aimed) {
        if (cones.full()) {
            block.lamps[i].light = {};
            continue;
        }
        const int index = cones.count();
        block.spots[index] = cones.add(caster(submitted[order[i]]), viewer, next);
        block.lamps[i].place = float(-2 - index);
    }
}

Lamps::Entry Lamps::entry(const Lamp& lamp, int place, Vector3 viewer) const {
    const float shade = place < 0 ? 0 : cubes.place(place).strength;
    const float visible = open(lamp) ? 1 : 1 - smoothstep(roomFade, roomLimit, distanceTo(lamp, viewer));
    const float gain = lamp.mount == Mount::room ? bounce : 1;
    const float reach = reachOf(lamp, shade), half = (lamp.cone ? thrown : core) * lamp.radius;
    return {lamp.position,
            1 / (half * half),
            lamp.light * visible * gain,
            1 / (reach * reach),
            static_cast<float>(place),
            shade,
            open(lamp) ? 1.0f : 0.0f,
            -1};
}

// Moving lamps have no place, and a strong shadow never reaches the next whole number.
void Lamps::cast(const Movers& movers, Vector3 viewer) {
    if (!stage.enabled()) return;
    std::vector<MoverLamps::Candidate> candidates;
    for (size_t i = 0; i < assigned.size(); ++i) {
        const auto& lamp = block.lamps[i];
        candidates.push_back({lamp.position, 1 / std::sqrt(lamp.edge), Vector3Length(lamp.light), lamp.core});
    }
    stage.choose(candidates, movers, viewer);
    block.movers = stage.cells();
    for (size_t i = 0; i < assigned.size(); ++i)
        if (const auto place = stage.find(block.lamps[i].position))
            block.lamps[i].mover = float(*place) + std::min(stage.all()[*place].strength, 0.999f);
}
} // namespace rpc
