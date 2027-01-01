#include "graphics/lamps.hpp"

#include <cstring>
#include <iostream>
#include <set>
#include <stdexcept>
#include <string>

namespace {
// What reached the GPU. The stand-ins below replace every call to a device.
std::vector<std::byte> block, lists;
int uploads = 0;
} // namespace

namespace rpc::gpu {
SDL_GPUDevice* device() { return nullptr; }
SDL_GPUCommandBuffer* commands() { return nullptr; }
StorageBuffer::StorageBuffer(Uint32) {}
LampBuffers::LampBuffers(Bytes, Bytes) : lights(0), grid(0) {}
void LampBuffers::upload(SDL_GPUCommandBuffer*, Bytes entries, Bytes cells) const {
    block.assign(entries.begin(), entries.end());
    if (cells.empty()) return;
    lists.assign(cells.begin(), cells.end());
    ++uploads;
}
LampAtlas::LampAtlas(Uint32, Uint32) {}
SDL_GPURenderPass* LampAtlas::begin(int, const SDL_Rect&) const { return nullptr; }
SDL_GPURenderPass* LampAtlas::clear(int) const { return nullptr; }
void LampAtlas::aim(SDL_GPURenderPass*, const SDL_Rect&) const {}
} // namespace rpc::gpu

namespace {
using rpc::Lamps, rpc::Mount;
constexpr int upstairs = 16;
constexpr Vector3 room{2, 1, 2};

void check(bool valid, const std::string& message) {
    if (!valid) throw std::runtime_error(message);
}

// Sixteen bright lamps above a closed floor and eight faint ones in the room below.
void submit(Lamps& lamps, int below = 8) {
    for (int i = 0; i < upstairs; ++i) lamps.add({{1 + 0.1f * i, 6, 2}, 8, {5, 5, 5}, Mount::open});
    for (int i = 0; i < below; ++i) lamps.add({{1 + 0.1f * i, 3, 2}, 8, {0.1f, 0.1f, 0.1f}, Mount::open});
    lamps.add(rpc::Slab{4, 4.3f, {-20, -20, 20, 20}, {}});
}

// Publish one frame and return how often the lists went to the GPU.
int frame(Lamps& lamps, Vector3 viewer = room, int below = 8) {
    const int before = uploads;
    submit(lamps, below);
    lamps.publish(viewer);
    return uploads - before;
}

// Count the lamps of the room that light its floor.
int own() {
    Vector4 corner;
    std::memcpy(&corner, block.data(), sizeof(corner));
    const auto cell = [&](float value, float from) { return int(std::floor((value - from) / corner.w)); };
    const int x = cell(room.x, corner.x), y = cell(room.y, corner.y), z = cell(room.z, corner.z);
    const auto* list = reinterpret_cast<const uint8_t*>(lists.data()) + size_t((y * 64 + z) * 64 + x) * 16;
    int count = 0;
    for (int i = 0; i < 16; ++i) {
        if (list[i] == 255) continue;
        Vector3 at;
        std::memcpy(&at, block.data() + Lamps::head + list[i] * 48, sizeof(at));
        count += at.y < 4;
    }
    return count;
}

void switchingShadowsWhileStanding() {
    Lamps lamps;
    check(frame(lamps) == 1 && own() == 8, "With shadows the room keeps its own lamps");
    const auto high = lists;
    check(frame(lamps) == 0, "A still scene needs no new lists");
    lamps.shadows().enable(false);
    check(frame(lamps) == 1 && own() == 0, "Without shadows the bright lamps shine through at once");
    check(frame(lamps) == 0 && !lamps.stale(), "One new selection is enough");
    lamps.shadows().enable(false);
    check(frame(lamps) == 0, "The same setting changes nothing");
    lamps.shadows().enable(true);
    check(frame(lamps) == 1 && lists == high, "The same place looks the same again");
    check(frame(lamps) == 0 && lamps.stale(), "The lamps wait for their shadows");
    lamps.shadows().enable(false);
    lamps.shadows().enable(true);
    check(frame(lamps) == 1 && lists == high && lamps.stale(), "Two switches within a frame need new places as well");
    check(frame(lamps) == 0, "One new selection is enough after two switches");
}

void stepsAndDaylight() {
    Lamps lamps;
    frame(lamps);
    const auto night = lists;
    check(frame(lamps, {9, 1, 2}) == 0 && frame(lamps, {11, 1, 2}) == 1, "Only longer ways need new lists");
    check(frame(lamps) == 1 && lists == night, "The lists do not depend on the way there");
    check(frame(lamps, room, 0) == 1 && own() == 0, "Lamps that go out at dawn leave the lists");
    check(frame(lamps) == 1 && lists == night, "The same lamps return at dusk");
}

void savedFixturesKeepTheirFloors() {
    Lamps lamps;
    submit(lamps);
    lamps.saveFixtures();
    lamps.publish(room);
    const auto first = lists;
    lamps.useFixtures();
    lamps.publish({12, 1, 2});
    lamps.useFixtures();
    lamps.publish(room);
    check(lists == first && own() == 8, "Saved lamps come back with the floors of their building");
}

// A street lamp as the block for the shaders describes it.
rpc::MoverLamps::Candidate street(float x, float y = 4) { return {{x, y, 0}, 20, 1, 0.15f}; }

rpc::Movers person(float x, int count = 1) {
    const std::vector<rpc::Sphere> body(count, {{x, 0.9f, 0}, 1.2f});
    return {body, body};
}

void peopleTakeTheLampsAroundThem() {
    rpc::MoverLamps stage;
    const std::vector row{street(0), street(8), street(16), street(24), street(32), street(40), street(4, -3)};
    const auto walk = [&](float x, int frames, int count = 1) {
        for (int i = 0; i < frames; ++i) stage.choose(row, person(x, count), {x, 1.7f, 2});
    };
    const auto strength = [&](float x, float y = 4) {
        const auto place = stage.find({x, y, 0});
        return place ? stage.all()[*place].strength : 0.0f;
    };
    walk(1, 40);
    check(strength(0) == 0, "Without the option no lamp draws people");
    stage.enable(true);
    walk(1, 1);
    check(strength(0) > 0 && strength(0) < 0.1f, "A shadow fades in");
    walk(1, 40);
    check(strength(0) == 1 && strength(8) == 1 && strength(40) == 0, "The lamps nearby throw the shadow");
    check(strength(4, -3) == 0, "Light from the storey below takes no place");

    float last[6]{1, 1, strength(16), 0, 0, 0};
    for (float x = 1; x < 39; x += 0.1f) {
        walk(x, 1);
        for (int i = 0; i < 6; ++i) {
            const float now = strength(8.0f * i);
            check(std::abs(now - last[i]) < 0.05f, "A shadow jumps on the way to the next lamp");
            last[i] = now;
        }
    }
    check(strength(40) == 1 && strength(0) == 0, "The lamps follow the walk");

    walk(1, 80, 40);
    int taken = 0;
    for (const auto& place : stage.all()) taken += place.taken;
    check(taken == 1 && strength(0) == 1, "In a crowd only the best lamp is worth its price");
}

// Whoever stands below a lamp is found straight down, never above it.
void marksCoverTheFigure() {
    rpc::MoverLamps stage;
    stage.enable(true);
    stage.choose(std::array{street(0)}, person(0), {0, 1.7f, 2});
    const auto marked = [&](int face, int x, int y) {
        const int bit = face * 256 + y * 16 + x;
        return (stage.cells()[bit / 32] >> (bit % 32) & 1) != 0;
    };
    check(marked(3, 8, 8) && marked(3, 7, 7) && !marked(3, 0, 0), "The cells below the lamp hold the figure");
    for (int i = 0; i < 256; ++i) check(!marked(2, i % 16, i / 16), "Nobody stands above the lamp");
}
} // namespace

int main() {
    try {
        switchingShadowsWhileStanding();
        stepsAndDaylight();
        savedFixturesKeepTheirFloors();
        peopleTakeTheLampsAroundThem();
        marksCoverTheFigure();
    } catch (const std::exception& error) {
        std::cerr << error.what() << '\n';
        return 1;
    }
}
