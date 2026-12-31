#include "graphics/lamp_grid.hpp"

#include <algorithm>
#include <cstring>
#include <iostream>
#include <random>
#include <set>
#include <stdexcept>
#include <string>

namespace {
using rpc::LampGrid, rpc::LampSphere, rpc::Slab;

void check(bool valid, const std::string& message) {
    if (!valid) throw std::runtime_error(message);
}

// The lamps listed for a point in the fine grid, or in the coarse one.
std::set<int> listed(const LampGrid& grid, Vector3 point, int level = 0) {
    const auto& at = grid.corners()[level];
    const auto cell = [&](float value, float corner) { return int(std::floor((value - corner) / at.w)); };
    const int x = cell(point.x, at.x), y = cell(point.y, at.y), z = cell(point.z, at.z);
    const auto* list = reinterpret_cast<const uint8_t*>(grid.lists().data()) +
                       size_t(((level * LampGrid::layers + y) * LampGrid::side + z) * LampGrid::side + x) * LampGrid::listed;
    std::set<int> found(list, list + LampGrid::listed);
    found.erase(255);
    return found;
}

bool all(const std::set<int>& list, int from, int to) {
    for (int i = from; i < to; ++i)
        if (!list.contains(i)) return false;
    return true;
}

// Eight faint lamps in a room below sixteen bright ones on the next storey.
constexpr int upstairs = 16, lamps = 24;
std::vector<LampSphere> storeys(float shadowFrom, float height = 6) {
    std::vector<LampSphere> result;
    for (int i = 0; i < lamps; ++i) {
        const bool above = i < upstairs;
        result.push_back({{1 + 0.1f * i, above ? height : 3.0f, 2}, 18, above ? 5.0f : 0.1f});
        result.back().shadowFrom = shadowFrom;
    }
    return result;
}

const Slab floorPlate{4, 4.3f, {-20, -20, 20, 20}, {}};
constexpr Vector3 room{2, 1, 2};

void storeysKeepTheirLamps() {
    LampGrid grid;
    grid.rebuild({}, storeys(0.5f), {floorPlate});
    check(all(listed(grid, room), upstairs, lamps), "The closed floor must leave the room its own lamps");
    check(all(listed(grid, room), 0, LampGrid::listed - (lamps - upstairs)), "The nearest hidden lamps fill the free places");
    check(all(listed(grid, {2, 9, 2}), 0, upstairs), "The storey above keeps its lamps");
}

void onlyShadowsHide() {
    LampGrid plain, grid;
    plain.rebuild({}, storeys(INFINITY));
    check(all(listed(plain, room), 0, upstairs), "The test needs a crowded cell");
    const auto same = [&] { return std::ranges::equal(plain.lists(), grid.lists()); };
    grid.rebuild({}, storeys(INFINITY), {floorPlate});
    check(same(), "Without shadows the lamps shine through the floor and keep their places");
    grid.rebuild({}, storeys(0.5f, 4.7f), {floorPlate});
    check(all(listed(grid, room), 0, upstairs), "The shadow skips a floor right below the lamp");
}

void openingsStayLit() {
    LampGrid grid;
    auto stairs = floorPlate;
    stairs.openings = {{2, 1, 3, 3}};
    grid.rebuild({}, storeys(0.5f), {stairs});
    check(all(listed(grid, room), 0, upstairs), "Light falls down the stairs");
    auto terrace = floorPlate;
    terrace.area.front = 5;
    grid.rebuild({}, storeys(0.5f), {terrace});
    check(all(listed(grid, {2, 1, 10}), 0, upstairs), "Light leaves the building past the edge of the floor");
    check(all(listed(grid, room), upstairs, lamps), "The room below the terrace stays covered");
}

void coarseCells() {
    LampGrid grid;
    const Slab ground{0, -INFINITY, {-60, -60, 60, 60}, {}};
    auto spheres = storeys(0.5f);
    for (int i = 0; i < upstairs; ++i) spheres[i].center.y = -1;
    grid.rebuild({}, spheres, {ground});
    check(all(listed(grid, room, 1), upstairs, lamps), "The garage must not take the street's places in the coarse grid");
}

void movingLampsComeAndGo() {
    LampGrid grid;
    grid.rebuild({}, storeys(0.5f), {floorPlate});
    const auto before = listed(grid, room);
    grid.move({{room, 9, 50}});
    check(listed(grid, room).contains(lamps), "A passing car lights the room");
    grid.move({});
    check(listed(grid, room) == before, "The fixed lamps return after the car");
}

// Eight cars fill the places of the hidden lamps before a ninth one takes the faintest lamp of the room.
void carsReplaceHiddenLampsFirst() {
    LampGrid grid;
    grid.rebuild({}, storeys(0.5f), {floorPlate});
    const auto before = listed(grid, room);
    std::vector<LampSphere> cars;
    for (int count = 1; count <= 9; ++count) {
        cars.push_back({room, 9, 50});
        grid.move(cars);
        const auto list = listed(grid, room);
        check(all(list, lamps, lamps + count), "Every car lights the room");
        check(all(list, upstairs, lamps) == (count <= 8), "Hidden lamps give way before those of the room");
        check(list.size() == LampGrid::listed, "Lamps must not be listed twice");
    }
    grid.move({cars.front()});
    check(all(listed(grid, room), upstairs, lamps), "The places are free again in the next frame");
    grid.move({});
    check(listed(grid, room) == before, "The hidden lamps return as well");
}

// Earlier places, shadows and cars leave no trace, not even in the order of a list.
void pastLeavesNoTrace() {
    const auto alike = [](const LampGrid& a, const LampGrid& b) { return std::ranges::equal(a.lists(), b.lists()); };
    const std::vector<LampSphere> faint(3, {room, 9, 0.2f});
    std::vector<LampSphere> bright;
    for (int i = 0; i < 20; ++i) bright.push_back({room, 9, 50.0f + i});
    LampGrid used, fresh;
    used.rebuild({40, 0, 40}, storeys(INFINITY));
    used.move(bright);
    used.rebuild({}, storeys(0.5f), {floorPlate});
    fresh.rebuild({}, storeys(0.5f), {floorPlate});
    check(alike(used, fresh), "The way to a place must not change its lists");
    check(!used.move({}), "Without moving lamps the lists stay as they are");
    check(used.move(bright) && !alike(used, fresh), "The cars need places");
    check(used.move({}) && alike(used, fresh), "Every lamp returns to its own place");
    used.move(bright);
    used.move(faint);
    fresh.move(faint);
    check(alike(used, fresh), "Bright cars must not outrank the faint ones that follow them");
}

// Garage lamps stay out of the street except at the ramp, and only while they cast shadows.
void rampLightsTheStreet() {
    const Slab ground{0, -INFINITY, {-60, -60, 60, 60}, {{20, 0, 30, 30}}};
    auto spheres = storeys(0.5f);
    for (int i = 0; i < upstairs; ++i) spheres[i].center = {15 + 0.1f * i, -1, 10};
    for (int i = upstairs; i < lamps; ++i) spheres[i].center = {15, 3, 10};
    LampGrid grid;
    grid.rebuild({}, spheres, {ground});
    check(all(listed(grid, {22, 1, 10}), 0, upstairs), "Light comes up the ramp");
    check(all(listed(grid, {10, 1, 10}), upstairs, lamps), "The closed street keeps its own lamps");
    for (int i = 0; i < upstairs; i += 2) spheres[i].shadowFrom = INFINITY;
    grid.rebuild({}, spheres, {ground});
    const auto mixed = listed(grid, {10, 1, 10});
    check(mixed.contains(0) && !mixed.contains(1), "Lamps without a shadow keep shining through the street");
}

// The quick test for a whole lamp must never skip a slab that hides one of its cells.
void quickTestMissesNothing() {
    std::mt19937 random(7);
    const auto in = [&](float from, float to) { return std::uniform_real_distribution(from, to)(random); };
    int hidden = 0;
    for (int i = 0; i < 200000; ++i) {
        const float left = in(-30, 20), back = in(-30, 20), bottom = in(-6, 20);
        const Slab slab{bottom, bottom + in(0, 0.5f), {left, back, left + in(5, 60), back + in(5, 60)}, {}};
        LampSphere lamp{{in(-30, 30), in(-6, 25), in(-30, 30)}, in(3, 30), 1};
        lamp.shadowFrom = 0.5f;
        const float size = i % 2 ? 4 : 16;
        const auto cell = [&](float value) { return (std::floor((value + in(-20, 20)) / size) + 0.5f) * size; };
        const Vector3 center{cell(lamp.center.x), cell(lamp.center.y), cell(lamp.center.z)};
        const auto gap = [&](float a, float b) { return std::max(0.0f, std::abs(a - b) - size / 2); };
        const Vector3 away{gap(center.x, lamp.center.x), gap(center.y, lamp.center.y), gap(center.z, lamp.center.z)};
        if (Vector3Length(away) >= lamp.reach || !slab.hides(lamp, center, size)) continue;
        ++hidden;
        check(slab.meets(lamp), "A slab in the way was skipped");
        lamp.shadowFrom = INFINITY;
        check(!slab.meets(lamp), "Lamps without shadows need no floors");
    }
    check(hidden > 1000, "The random cases must hide some lamps");
}
} // namespace

int main() {
    try {
        storeysKeepTheirLamps();
        onlyShadowsHide();
        openingsStayLit();
        coarseCells();
        movingLampsComeAndGo();
        carsReplaceHiddenLampsFirst();
        pastLeavesNoTrace();
        rampLightsTheStreet();
        quickTestMissesNothing();
    } catch (const std::exception& error) {
        std::cerr << error.what() << '\n';
        return 1;
    }
}
