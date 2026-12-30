// Native graphics checks for the 14-byte journal and 360-degree tattoos.
#include "ink_wrap_catalog.hpp"
#include "ink_wrap_rays.hpp"
#include "ink_wrap_strength.hpp"
#include <cstdio>
#include <future>

namespace {
using namespace fixture;

void continuous(int body, const Probe& probe) {
    // Row 134 of the nocturnal bridge is solid black across its entire 224px period.
    auto skin = render(probe.place(body, 240, 160, 283));
    float high = 0;
    for (auto uv : probe.row(0.004f))
        high = std::max(high, sample(skin, uv).x);
    check(high < 45, "Gap at a filtered UV seam");
}

// The pink sun appears once per complete bridge. Ignore isolated pink window pixels.
void turns(int body, const Probe& probe, int mm, int rotation, int expected) {
    const auto skin = render(probe.place(body, 240, mm, rotation));
    const auto row = probe.row((84.5f - 128) * mm / 256000);
    std::array<bool, Probe::directions> pink{};
    Vector2 direction{};
    for (int i = 0; i < Probe::directions; ++i) {
        const auto c = sample(skin, row[i]);
        pink[i] = c.x > 172 && c.x - c.y > 89 && c.z > 87;
        if (pink[i]) direction += Vector2{std::cos(i * DEG2RAD), std::sin(i * DEG2RAD)};
    }
    int count = 0;
    for (int i = 0; i < Probe::directions; ++i) {
        auto at = [&](int j) { return pink[(i + j) % pink.size()]; };
        if (!at(0) && at(1) && at(2) && at(3)) ++count;
    }
    check(count == expected, "Non-integral or incorrectly sized band repeats");
    if (expected == 1) {
        const auto angle = std::atan2(direction.y, direction.x) * RAD2DEG;
        check(std::abs(std::remainder(angle - rotation, 360.0f)) < 18, "Incorrect angular placement");
    }
}

void allBands(int body, const Probe& probe, const Probe& opposite) {
    constexpr int mm = 124;
    std::vector<Probe::Ring> samples;
    for (int y = 0; y < 128; ++y)
        samples.push_back(probe.row((y - 63.5f) * mm / 128000));
    const auto untouched = opposite.row(0);
    for (int id : bands) {
        const auto skin = render(probe.place(body, id, mm, id % 360));
        for (int x = 0; x < Probe::directions; ++x) {
            float darkest = 255;
            for (const auto& row : samples)
                darkest = std::min(darkest, sample(skin, row[x]).x);
            if (darkest >= 205) std::fprintf(stderr, "body %d, ID %d at %d degrees\n", body, id, x);
            check(darkest < 205, "A band stops before completing the loop");
            check(sample(skin, untouched[x]).x > 254, "A band reached the opposite arm");
        }
    }
}

void geometry(int body) {
    const auto& map = surface(body);
    for (const auto& arm : map.arms) {
        continuous(body, Probe::limb(map, arm.root, arm.bend, 0.57f, true));
        continuous(body, Probe::limb(map, arm.bend, arm.end, 0.62f, true));
        const auto mid = Vector3Normalize(arm.bend - arm.root) + Vector3Normalize(arm.end - arm.bend);
        continuous(body, {map, arm.bend, Vector3Normalize(mid), map.starts[2], map.starts[3]});
    }
    for (const auto& leg : map.legs) {
        continuous(body, Probe::limb(map, leg.root, leg.bend, 0.55f, false));
        continuous(body, Probe::limb(map, leg.bend, leg.end, 0.45f, false));
        continuous(body, Probe::limb(map, leg.bend, leg.end, 0.86f, false));
    }
    continuous(body, Probe::waist(map, 0.20f));
    continuous(body, Probe::waist(map, 0.11f));
    auto arm = [&](int i) { return Probe::limb(map, map.arms[i].bend, map.arms[i].end, 0.60f, true); };
    allBands(body, arm(body - 1), arm(2 - body));
    for (int angle : {0, 90, 180, 270})
        turns(body, arm(1), 229, angle, 1);
    turns(body, arm(1), 118, 0, 2);
    turns(body, Probe::waist(map, 0.20f), 248, 26, body == 1 ? 4 : 3);
}

void playback() {
    const auto& map = surface(1);
    auto arm = map.arms[1];
    const auto band = Probe::limb(map, arm.bend, arm.end, 0.63f, true).place(1, 69, 160);
    const auto page = band + code(182, 1, map.starts[4] + 70, 1000, 32, 10);
    auto worker = std::async(std::launch::async, render, page, WHITE);
    auto equal = [](const Pixels& a, const Pixels& b) {
        return std::memcmp(a.data(), b.data(), sizeof(Color) * a.size()) == 0;
    };
    auto direct = render(page);
    check(equal(direct, worker.get()), "Worker changed pixels");
    check(!equal(direct, render(band)), "Missing full-size leg tattoo");
    const auto face = closest(map, 0, {0, 1.65f, -0.13f});
    auto ordinary = render(code(69, 1, face, 115, 82));
    auto fallback = render(code(69, 1, face, 115, 512 + 82));
    check(equal(ordinary, fallback), "Open surface did not retain the ordinary stamp");
    check(!equal(ordinary, Pixels(side * side, WHITE)), "Empty fallback stamp");
}
} // namespace

int main() {
    SetTraceLogLevel(LOG_WARNING);
    fixture::validateCodec();
    playback();
    fixture::catalogue();
    geometry(1);
    geometry(2);
    fixture::strength(1);
    fixture::strength(2);
    std::puts(
        "PASS 380 designs, 24 bands, 8 and 9 mip levels, 20 strengths, 360 rays, both bodies, replay and fallback");
}
