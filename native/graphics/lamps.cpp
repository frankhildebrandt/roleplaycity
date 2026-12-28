#include "lamps.hpp"

#include <algorithm>
#include <numeric>

namespace {
// Rooms fade out where their walls have long hidden the light. Street lamps stay visible for miles.
constexpr float roomFade = 85, roomLimit = 110;

// Multiples of the radius that the game assigns to a lamp.
constexpr float closed = 1.0f, furnished = 1.9f, outside = 2.7f, core = 0.35f;

// The visible cone below a street lamp ends about where it meets the pavement.
constexpr float coneReach = 0.5f, coneEdge = 0.77f;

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

bool sameFixture(const rpc::Lamp& a, const rpc::Lamp& b) {
    return a.radius == b.radius && a.mount == b.mount && Vector3DistanceSqr(a.position, b.position) < 0.0001f;
}
} // namespace

namespace rpc {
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

void Lamps::publish(Vector3 viewer) {
    if (submitted.empty() && known.empty()) return;
    const bool changed = rearranged(viewer);
    if (changed) arrange(viewer);
    cubes.advance();
    block.grid = grid.corners();
    if (order.empty()) block.grid[0].w = 0;
    for (size_t i = 0; i < order.size(); ++i)
        block.lamps[i] = entry(submitted[order[i]], assigned[i], viewer);
    const auto size = offsetof(Block, lamps) + order.size() * sizeof(Entry);
#ifdef RPC_GPU
    const bool uploadGrid = changed && !order.empty();
    buffers.publish(blockBytes().first(size), uploadGrid ? grid.lists() : std::span<const std::byte>{});
#else
    glBindBuffer(GL_UNIFORM_BUFFER, buffer);
    glBufferSubData(GL_UNIFORM_BUFFER, 0, static_cast<GLsizeiptr>(size), &block);
    glBindBuffer(GL_UNIFORM_BUFFER, 0);
#endif
    known.swap(submitted);
    submitted.clear();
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

float Lamps::reach(int place) const {
    const auto lamp = cubes.place(place).lamp;
    const auto it = std::find_if(known.begin(), known.end(), [&](const Lamp& other) {
        return Vector3DistanceSqr(other.position, lamp) < 0.0001f;
    });
    return it == known.end() ? 0 : reachOf(*it, 1);
}

// Brightness changes every frame at dusk. Only other fixtures or some steps need a new selection.
bool Lamps::rearranged(Vector3 viewer) const {
    return Vector3DistanceSqr(viewer, anchor) > 64 || submitted.size() != known.size() ||
           !std::equal(submitted.begin(), submitted.end(), known.begin(), sameFixture);
}

void Lamps::arrange(Vector3 viewer) {
    anchor = viewer;
    order.resize(submitted.size());
    std::iota(order.begin(), order.end(), 0);
    std::erase_if(order, [&](size_t i) {
        return !open(submitted[i]) && distanceTo(submitted[i], viewer) > roomLimit + 8;
    });
    std::stable_sort(order.begin(), order.end(), [&](size_t a, size_t b) {
        return distanceTo(submitted[a], viewer) < distanceTo(submitted[b], viewer);
    });
    if (order.size() > limit) order.resize(limit);

    std::vector<Vector3> fixed;
    std::vector<LampSphere> spheres;
    for (const auto i : order) {
        const auto& lamp = submitted[i];
        if (lamp.mount != Mount::moving) fixed.push_back(lamp.position);
        spheres.push_back({lamp.position, reachOf(lamp, 1), Vector3Length(lamp.light)});
    }
    cubes.assign(fixed);
    if (!spheres.empty()) grid.rebuild(viewer, spheres);
    assigned.clear();
    for (const auto i : order)
        assigned.push_back(cubes.find(submitted[i].position).value_or(-1));
}

Lamps::Entry Lamps::entry(const Lamp& lamp, int place, Vector3 viewer) const {
    const float shade = place < 0 ? 0 : cubes.place(place).strength;
    const float visible = open(lamp) ? 1 : 1 - smoothstep(roomFade, roomLimit, distanceTo(lamp, viewer));
    const float gain = lamp.mount == Mount::room ? bounce : 1;
    const float reach = reachOf(lamp, shade), half = core * lamp.radius;
    return {lamp.position,
            1 / (half * half),
            lamp.light * visible * gain,
            1 / (reach * reach),
            static_cast<float>(place),
            shade,
            open(lamp) ? 1.0f : 0.0f,
            0};
}
} // namespace rpc
