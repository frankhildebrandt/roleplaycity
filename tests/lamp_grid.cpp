#include "graphics/lamp_grid.hpp"

#include <algorithm>
#include <cstring>
#include <iostream>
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
    check(listed(grid, room).size() == LampGrid::listed, "Hidden lamps still fill free places");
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
} // namespace

int main() {
    try {
        storeysKeepTheirLamps();
        onlyShadowsHide();
        openingsStayLit();
        coarseCells();
        movingLampsComeAndGo();
    } catch (const std::exception& error) {
        std::cerr << error.what() << '\n';
        return 1;
    }
}
