#include "lamp_shadow_atlas.hpp"
#include "lamp_shadow_contacts.hpp"
#include <cstdio>
#include <numbers>
#include <random>
#include <utility>

namespace {
using namespace fixture;
constexpr float table = 2.40f - 0.779f;
constexpr vec3 up{0, 1, 0}, vase{0, -table, 0.18f};

struct Profile {
    float width = 0, step = 0, peak = 0, shift = 0;
};

// Move along an oblique edge at three sub-texel phases. Measure both the 10–90 % width and
// lateral steps of the 50 % contour so a blurred staircase cannot pass on width alone.
Profile profile(LampProbe& atlas, float height, bool old = false) {
    Profile result;
    int rows = 0, steps = 0;
    for (int angle = 0; angle < 180; angle += 3) {
        float a = angle * std::numbers::pi_v<float> / 180;
        vec3 edge{std::cos(a), 0, std::sin(a)}, along{-edge.z, 0, edge.x};
        for (float cut : {-0.008f, 0.f, 0.008f}) {
            atlas.hit = [=](vec3 d) { return dot(d * table - vase, edge) < cut ? table - height : table; };
            float last = 0, shift = 0;
            for (int j = -150; j <= 150; j += 2) {
                vec3 at = vase + edge * cut + along * (j * 0.001f);
                const auto crossing = [&](float level) {
                    float lo = -0.1f, hi = 0.1f;
                    for (int i = 0; i < 15; ++i) {
                        float mid = (lo + hi) / 2;
                        vec3 p = at + edge * mid;
                        float open = old ? atlas.before(p) : atlas.sample(p, up);
                        if (open < level)
                            lo = mid;
                        else
                            hi = mid;
                    }
                    return (lo + hi) * 500;
                };
                float middle = crossing(0.5f);
                float width = crossing(0.9f) - crossing(0.1f);
                check(width > 1 && width < 100 && std::abs(middle) < 33, "Lost or displaced edge");
                result.width += width;
                shift += middle;
                ++rows;
                if (j > -150) {
                    float step = std::abs(last - middle);
                    result.step += step;
                    result.peak = std::max(result.peak, step);
                    ++steps;
                }
                last = middle;
            }
            result.shift += std::abs(shift);
        }
    }
    return {result.width / rows, result.step / steps, result.peak, result.shift / rows};
}

// Height in mm at the occupied texel centres of the -Y face. LOD0 of blumenvase at z = -6.67,
// tulpen lifted 84 mm, lamp at (-3.75, 2.40, -6.85). Rows run along Z, columns along X.
float bouquet(vec3 d) {
    static constexpr int mm[11][12] = {{0, 0, 0, 0, 0, 0, 355, 376, 379, 0, 0, 0},
                                       {0, 365, 0, 0, 0, 377, 371, 378, 370, 0, 0, 0},
                                       {387, 387, 380, 390, 120, 139, 371, 372, 380, 0, 0, 0},
                                       {371, 383, 387, 386, 258, 177, 262, 256, 113, 0, 0, 0},
                                       {0, 377, 381, 362, 263, 215, 216, 233, 406, 409, 0, 0},
                                       {0, 386, 389, 120, 460, 459, 477, 476, 423, 413, 405, 404},
                                       {0, 0, 0, 265, 480, 472, 472, 474, 412, 421, 414, 425},
                                       {0, 423, 441, 421, 473, 472, 472, 451, 421, 413, 402, 0},
                                       {0, 423, 431, 428, 413, 467, 480, 466, 417, 410, 0, 0},
                                       {0, 430, 434, 430, 436, 0, 294, 303, 0, 0, 0, 0},
                                       {0, 438, 415, 426, 0, 0, 0, 319, 0, 0, 0, 0}};
    int x = int(std::floor(64 * d.x)) + 6, z = int(std::floor(64 * d.z)) - 3;
    return table - (x >= 0 && x < 12 && z >= 0 && z < 11 ? mm[z][x] * 0.001f : 0.f);
}

// Keep the vase planted while softening the tallest steps around the flowers.
void reference() {
    LampProbe atlas;
    atlas.hit = bouquet;
    float peak[2]{}, mass[2]{}, core = 0;
    int count = 0;
    for (int pass = 0; pass < 2; ++pass) {
        auto shade = [&](vec3 p) { return 1 - (pass ? atlas.sample(p, up) : atlas.before(p)); };
        for (int z = 0; z < 410; z += 2)
            for (int x = -200; x <= 200; x += 2) {
                vec3 p{x * 0.001f, -table, z * 0.001f};
                float dark = shade(p);
                mass[pass] += dark;
                float dx = shade(p + vec3{0.001f, 0, 0}) - dark;
                float dz = shade(p + vec3{0, 0, 0.001f}) - dark;
                peak[pass] = std::max(peak[pass], std::hypot(dx, dz));
                if (pass && dot(p - vase, p - vase) < 0.045f * 0.045f) {
                    core += dark;
                    ++count;
                }
            }
    }
    std::printf("Linde: peak/mm %.4f -> %.4f, core %.4f, area ratio %.3f\n", peak[0], peak[1], core / count,
                mass[1] / mass[0]);
    check(peak[1] < peak[0] * 0.6f && core / count > 0.99f && std::abs(mass[1] / mass[0] - 1) < 0.09f,
          "Bouquet lost contact or retained a hard outline");
}

// Count bilinear lookups over the 1.104 m tabletop under the six pendants at full shadow strength.
// Only the nearest cube contains the bouquet. The other five see the receiver alone.
void cost(float retreat) {
    LampProbe atlas;
    vec3 eye{-0.31f, -0.78f, 1.61f + retreat};
    int points = 0, before = 0, after = 0, peak = 0;
    for (int z = -55; z <= 55; ++z)
        for (int x = -55; x <= 55; ++x) {
            if (x * x + z * z > 55.2f * 55.2f) continue;
            vec3 p{x * 0.01f, -table, z * 0.01f + 0.35f};
            float distance = std::sqrt(dot(p - eye, p - eye));
            ++points;
            for (float dx : {0.f, 3.75f, 7.5f})
                for (float dz : {0.f, 4.f}) {
                    vec3 ray = p - vec3{dx, 0, dz};
                    if (dot(ray, ray) >= 7.6f * 7.6f) continue;
                    atlas.hit =
                        dx == 0 && dz == 0 ? bouquet : [](vec3 d) { return d.y < 0 ? -table / d.y : 32.f; };
                    atlas.sample(ray, up, distance);
                    ++before;
                    after += atlas.taps;
                    peak = std::max(peak, atlas.taps);
                }
        }
    std::printf("Linde +%.0f m: %.3f -> %.3f taps/point (%d points, max %d/lamp)\n", retreat,
                double(before) / points, double(after) / points, points, peak);
    check(after <= before * (retreat == 0 ? 2.0 : 1.05), "Filtered too many lamps");
}

// A wide silhouette alone cannot expose a filter that washes out a single column of shadow texels.
void narrow(int size) {
    LampProbe atlas;
    atlas.lampShadow = size;
    auto chair = behind(atlas, 1.62f, 0.015f, 0.45f);
    auto lowLamp = behind(atlas, 1.62f, 0.020f, 0.70f);
    auto highLamp = behind(atlas, 2.40f, 0.020f, 0.70f);
    auto bottle = behind(atlas, 2.40f, 0.032f, 0.28f);
    float door = doorContrast(atlas);
    int taps = chair.taps + lowLamp.taps + highLamp.taps + bottle.taps;
    std::printf("%d: chair %.3f, table %.3f/%.3f, bottle %.3f, door contrast %.3f, %d taps\n", size,
                chair.mean, lowLamp.mean, highLamp.mean, bottle.mean, door, taps);
    bool full = size == 128;
    check(chair.mean > (full ? 0.65f : 0.27f), "Chair leg lost its shadow");
    check(lowLamp.mean > (full ? 0.85f : 0.45f) && highLamp.mean > (full ? 0.66f : 0.175f),
          "Table leg lost its shadow");
    check(bottle.mean > (full ? 0.78f : 0.39f), "Bottle lost its shadow");
    check(door > (full ? 0.30f : 0.20f), "Door edge washed out");
    check(taps <= (full ? 20107 : 18053), "More taps than the original wide filter");
    if (full) {
        check(chair.weakest > 0.5f && bottle.weakest > 0.65f, "Contact lost at a sub-texel position");
        check(behind(atlas, 1.62f, 0.006f, 0.060f).mean > 0.4f, "Low glass stem lost its shadow");
    }
}

// Sweep the camera past both ends of the fade with a blocker the original bias misses entirely.
void motion(LampProbe& atlas) {
    atlas.hit = [](vec3) { return table - 0.020f; };
    check(atlas.before(vase) == 1 && atlas.sample(vase, up) == 0 && atlas.taps <= 3, "Missing low contact");
    float last = 0;
    for (int mm = 1700; mm <= 4200; ++mm) {
        float open = atlas.sample(vase, up, mm * 0.001f);
        check(open >= last - 1e-6f && open - last < 0.0012f, "Camera fade jumped");
        last = open;
    }
    check(last == 1 && atlas.taps == 1, "Extra distant comparisons");
    check(atlas.sample(vec3{0, -6, 0}, up) == 0 && atlas.taps == 1, "Distant light filtered");
    check(atlas.sample(vec3{}, up) == 1 && atlas.taps == 0, "Sample inside near plane");
    atlas.lamp[0].place = -2;
    check(atlas.sample(vase, up) == 1 && atlas.taps == 0, "Spot sampled a depth cube");
}

// A 12 m street lamp must retain the old depth cutoff on the full-size cube.
void street() {
    LampProbe atlas;
    vec3 pavement{0, -12, 0};
    for (float height : {0.40f, 0.42f}) {
        atlas.hit = [=](vec3) { return 12 - height; };
        float old = atlas.before(pavement);
        check(atlas.sample(pavement, up) == old && atlas.taps == 1, "Distant shadow changed");
    }
}

// Move a receiver in 0.1 mm steps behind a fixed edge. A single depth threshold would pop here.
void receiver(int size) {
    LampProbe atlas;
    atlas.lampShadow = size;
    atlas.hit = [](vec3 d) { return d.x < 0 ? 1.52f : 32.f; };
    float peak = 0;
    for (int x = -70; x <= 70; ++x) {
        float last = 0;
        for (int i = 0; i <= 1100; ++i) {
            float open = atlas.sample({x * 0.001f, -1.55f - i * 0.0001f, 0.18f}, up);
            if (i) peak = std::max(peak, std::abs(open - last));
            last = open;
        }
    }
    std::printf("%d: peak receiver step %.6f\n", size, peak);
    check(peak < 0.003f, "Receiver crossed a hard depth threshold");
}

// Trace a cocktail shadow across the counter at Velvet Finch, over twelve kilometres from the origin.
void bar(int size) {
    LampProbe atlas;
    atlas.lampShadow = size;
    atlas.lamp[0].position = {424.45f, 2.21f, 12332.8f};
    atlas.hit = [](vec3 d) { return d.y < 0 ? (d.x < 0 ? -0.965f : -1.19f) / d.y : 32.f; };
    float last = 0;
    for (int i = -1500; i <= 1500; ++i) {
        vec3 ray{0.00005f * i, -1.19f, 1.4f + 0.00004f * i};
        float open = atlas.sample(ray, up, 2.18f);
        check(open >= last - 0.001f && open - last < 0.005f, "Bar shadow flickered");
        if (i == 0) check(std::abs(open - 0.5f) < 0.002f, "Bar shadow moved");
        last = open;
    }
    check(last == 1, "Bar shadow did not clear");
}

// Cross every signed edge and corner, with opposite blocker depths on its two sides.
float seams(LampProbe& atlas) {
    float peak = 0;
    for (int tile = 0; tile < 144; ++tile) {
        atlas.lamp[0].place = float(tile);
        for (int axis = 0; axis < 3; ++axis)
            for (int mask = 0; mask < 8; ++mask) {
                vec3 a{}, b{}, c{};
                a[axis] = mask & 1 ? -1 : 1;
                b[(axis + 1) % 3] = mask & 2 ? -1 : 1;
                c[(axis + 2) % 3] = mask & 4 ? -1 : 1;
                vec3 target = a + b * 0.27f + c * 0.61f;
                atlas.hit = [=](vec3 d) { return dot(d - target, d - target) < 0.01f ? 0.7f : 32.f; };
                check(atlas.sample(target, -unit(target)) == 0, "Mirrored cube face");
                vec3 side = a - b;
                atlas.hit = [=](vec3 d) { return dot(d, side) < 0 ? 0.7f : 32.f; };
                for (float z : {0.37f, 1.f}) {
                    vec3 ray = a + b + c * z, n = -unit(ray);
                    check(atlas.sample(ray - side * 0.1f, n) == 0 && atlas.sample(ray + side * 0.1f, n) == 1,
                          "Wrong face orientation");
                    for (float distance : {1.f, 3.f, 5.f}) {
                        float left = atlas.sample(ray - side * 0.00001f, n, distance);
                        float right = atlas.sample(ray + side * 0.00001f, n, distance);
                        peak = std::max(peak, std::abs(left - right));
                        check(atlas.taps <= (distance < 4 ? 6 : 3), "Whole filter repeated across the rim");
                    }
                }
            }
    }
    check(peak < 0.001f, "Cube seam jumped");
    return peak;
}

// Grazing planes and disturbed shading normals stress both bias and projection, including the coarse atlas.
std::pair<float, int> slopes(LampProbe& atlas) {
    std::mt19937 rng(4588);
    std::uniform_real_distribution<float> random(-1, 1);
    auto direction = [&] { return unit(vec3{random(rng), random(rng), random(rng)}); };
    float worst = 0;
    int peak = 0;
    for (int i = 0; i < 150000; ++i) {
        atlas.lamp[0].place = float(i % 144);
        float radius = i < 100000 ? 2.5f + 1.6f * random(rng) : 17.7f + 14.2f * random(rng);
        vec3 point = direction() * radius;
        vec3 plane = direction();
        if (dot(point, plane) > 0) plane = -plane;
        atlas.hit = [=](vec3 d) { return dot(d, plane) < 0 ? dot(point, plane) / dot(d, plane) : 32.f; };
        vec3 n = unit(plane + direction() * (i % 2 ? 0.25f : 0.f));
        float open = atlas.sample(point, n, 2.6f + 1.6f * random(rng));
        worst = std::max(worst, 1 - open);
        peak = std::max(peak, atlas.taps);
    }
    check(worst < 0.001f && peak <= 9, "Self-shadow or excessive sampling");
    return {worst, peak};
}
} // namespace

int main() try {
    reference();
    cost(0);
    cost(8);
    street();
    for (int size : {128, 64}) {
        LampProbe atlas;
        atlas.lampShadow = size;
        auto old = profile(atlas, 0.32f, true), contact = profile(atlas, 0.020f),
             soft = profile(atlas, 0.32f);
        std::printf("%d: old/contact/high width %.2f/%.2f/%.2f mm, shift %.2f/%.2f/%.2f mm, "
                    "step %.3f -> %.3f mm, peak %.3f -> %.3f mm\n",
                    size, old.width, contact.width, soft.width, old.shift, contact.shift, soft.shift,
                    old.step, soft.step, old.peak, soft.peak);
        check(contact.width < 0.85f * old.width && soft.width > contact.width * 1.8f && soft.width < 70 &&
                  std::max(contact.shift, soft.shift) < 0.85f * old.shift && soft.step < 0.8f * old.step &&
                  soft.peak < 0.8f * old.peak,
              "No contact or silhouette improvement");
        motion(atlas);
        narrow(size);
        receiver(size);
        bar(size);
        for (bool metal : {true, false}) {
            atlas.metal = metal;
            float seam = seams(atlas);
            auto [worst, peak] = slopes(atlas);
            std::printf("%d %s UV: worst seam %.6f, self-shadow %.6f, peak %d taps\n", size,
                        metal ? "Metal" : "GL", seam, worst, peak);
        }
    }
    std::puts("PASS lamp shadow edges");
} catch (const std::exception& e) {
    std::fprintf(stderr, "FAIL lamp shadow edges: %s\n", e.what());
    return 1;
}
