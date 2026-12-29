#pragma once

#include "ink_wrap_rays.hpp"
#include "graphics/ink_gutter.hpp"
#include "graphics/ink_layer.hpp"

namespace fixture {
// A filtered seam is still part of one stroke. A second owner would darken translucent ink.
inline void coverage(int body) {
    const auto& map = surface(body);
    const auto& gutter = Gutter::get(body);
    std::vector<uint8_t> seen(side * side);
    for (int id = 0; id < int(map.faces.size()); ++id) {
        SkinTriangle(map, id).scan([&](int y, int left, int right) {
            for (int x = left; x < right; ++x)
                check(!seen[y * side + x]++, "Shared skin pixel painted twice");
        });
        for (int address : gutter.pixels(id))
            check(!seen[address]++, "UV gutter overlaps another face");
    }
}

// For white skin, reducing premultiplied pigment should move every RGB channel
// towards white by the same fraction. Each rounded channel may differ by one.
template <class Place> void levels(Place place) {
    const auto full = render(place(100));
    std::vector<int> painted;
    for (int i = 0; i < side * side; ++i) {
        const auto p = full[i];
        if (p.r != 255 || p.g != 255 || p.b != 255) painted.push_back(i);
    }
    check(painted.size() > 500, "Empty reference tattoo");
    for (int strength = 5; strength < 100; strength += 5) {
        const auto image = render(place(strength));
        auto matches = [strength](int original, int result) {
            const int expected = 255 - ((255 - original) * strength + 50) / 100;
            return std::abs(expected - result) <= 1;
        };
        for (int i : painted) {
            const auto p = full[i], q = image[i];
            check(matches(p.r, q.r) && matches(p.g, q.g) && matches(p.b, q.b) && q.a == 255,
                  "Incorrect strength or duplicate pigment at a UV seam");
        }
    }
}

// A flat half-strength stamp crosses four UV islands at the spine between the shoulder blades.
inline void backSeam(int body) {
    const auto& map = surface(body);
    const int face = closest(map, 1, map.pelvis + Vector3{0, 0.43f, 0.07f});
    const auto origin = center(map, face);
    const auto skin = render(code(57, body, face, 275, 0, 9, 1365, 1365, 50));
    int samples = 0;
    for (const auto& point : map.points) {
        if (std::abs(point.position.x) > 1e-5f || Vector3Distance(point.position, origin) > 0.08f) continue;
        const auto red = sample(skin, point.uv).x;
        check(std::abs(red - 130) < 2, "Single stamp lost strength at a back seam");
        ++samples;
    }
    check(samples >= 12, "Missing back seam samples");
}

inline void strength(int body) {
    coverage(body);
    backSeam(body);
    Layer layer;
    for (int value = 5; value <= 100; value += 5) {
        check(layer.decode(code(264, body, 15, 1000, 0, 10, 200, 400, value)), "Rejected strength");
        check(layer.body == body && layer.strength == value, "Incorrect body or strength");
    }
    constexpr std::string_view alphabet = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-_";
    auto invalid = code(69, body, 12, 150, 512);
    for (int digit = 0; digit < 64; ++digit) {
        invalid[6] = alphabet[digit];
        const bool valid = digit < 60 && digit % 3 != 0;
        check(layer.decode(invalid) == valid, "Invisible layer or reserved body accepted");
    }
    const auto& map = surface(body);
    const auto& arm = map.arms[body - 1];
    const auto probe = Probe::limb(map, arm.bend, arm.end, 0.6f, true);
    const int face = closest(map, 1, map.pelvis + Vector3{0, 0.24f, 0.15f});
    levels(
        [&](int percent) { return code(165, body, face, 275, 18, body == 1 ? 9 : 10, 1365, 1365, percent); });
    levels([&](int percent) { return probe.place(body, 236, 155, 54, body == 1 ? 9 : 4, percent); });
    for (int id = 297; id <= designs; ++id)
        levels([&](int percent) { return code(id, body, face, 150, 19, 9, 1365, 1365, percent); });

    // One half-strength stroke should stay half-strength across the seam.
    // Two separate half-strength layers leave one quarter of the base skin visible.
    const auto half = probe.place(body, 240, 160, 164, 9, 50);
    const auto single = render(half), twice = render(half + half);
    for (auto uv : probe.row(0.004f)) {
        const float a = sample(single, uv).x, b = sample(twice, uv).x;
        check(a >= 128 && a <= 143 && b >= 65 && b <= 85, "Incorrect stacked transparency");
    }
}
} // namespace fixture
