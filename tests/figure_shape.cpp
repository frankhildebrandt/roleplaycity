#include "graphics/figure_shape.hpp"
#include "graphics/skirt_fit.hpp"

#include <cmath>
#include <cstdio>
#include <stdexcept>

namespace {
using rpc::FigureField;
using rpc::Offset;

void check(bool ok, const char* message) {
    if (!ok) throw std::runtime_error(message);
}

// A positive determinant keeps the outside of a garment facing out.
float volume(const auto& field, Offset p) {
    auto tangent = [&](Offset axis) {
        const auto step = axis * 0.0005f;
        return axis + (field.at(p + step) - field.at(p - step)) * 1000;
    };
    const auto a = tangent({1, 0, 0}), b = tangent({0, 1, 0}), c = tangent({0, 0, 1});
    return a.x * (b.y * c.z - b.z * c.y) + a.y * (b.z * c.x - b.x * c.z) + a.z * (b.x * c.y - b.y * c.x);
}

void profile(int body) {
    const FigureField plain(body, {}), large(body, {1}), round(body, {0, 1});
    const float height = body == 2 ? 1.01f : 1.105f;
    const Offset waist{0.148f, height, -0.07f}, front{0, height, -0.16f};
    check(plain.at(waist) == Offset{} && plain.at(front) == Offset{}, "neutral waist changed");
    check(large.at(waist).x > 0.065f && large.at(front).z < -0.085f, "missing volume");
    check(round.at(front).z < -0.070f && round.at({0, height, 0.10f}).z == 0, "belly should only grow forward");
    const float y = body == 2 ? 0.673f : 0.76f;
    const FigureField strong(body, {.calfSize = 1}), slim(body, {.calfSize = -1});
    const Offset calf{0.216f, body == 2 ? 0.404f : 0.462f, 0.05f};
    check(strong.at(calf).x > 0.02f && strong.at(calf).z > 0.03f && slim.at(calf).x < 0, "missing calf volume");
    check(strong.at(waist) == Offset{} && strong.at({0.18f, 0.20f, 0}) == Offset{}, "calf moved the waist or ankle");
    for (float fullness : {0.0f, 1.0f}) {
        rpc::FigureShape shape{.fullness = fullness, .hipWidth = fullness, .thighSize = fullness};
        const FigureField middle(body, shape);
        const Offset inner{0.044f, y, 0};
        float previous = -1;
        for (int step = -4; step <= 4; ++step) {
            shape.thighGap = 0.25f * step;
            const FigureField current(body, shape);
            const float dx = current.at(inner).x;
            check(dx > previous, "gap direction");
            previous = dx;
            for (const auto& point : {Offset{0.155f, y, 0}, Offset{0, y, 0}, Offset{0.05f, y - 0.21f, 0},
                                      Offset{0.05f, height, 0}}) {
                check(middle.at(point) == current.at(point), "gap moved the outer leg, seam, knee or waist");
            }
        }
    }
    check(plain.at({0.04f, y, 0}).x < -0.016f, "hollow inner thigh");
    check(plain.at({0, y, 0}).x == 0 && plain.at({0.18f, y, 0}).x == 0, "shifted seam or outer leg");
}

// A hanging panel must clear independently enlarged thighs and calves and keep the exact belt profile.
void skirt(int body, const FigureField& field) {
    const float hip = body == 1 ? .978f : .880f;
    const rpc::SkirtField cloth(field, hip);
    for (float x : {0.0f, .07f, .14f, .19f, .25f}) {
        for (float z : {-.16f, -.07f, .01f, .10f}) {
            const Offset band{x, hip + .02f, z};
            check(cloth.at(band) == field.at(band), "skirt moved the waistband");
            for (float drop : {.04f, .12f, .18f, .32f, .50f, .71f}) {
                const Offset p{x, hip - drop, z};
                const auto d = cloth.at(p);
                check(cloth.at({-x, p.y, z}) == Offset{-d.x, d.y, d.z}, "asymmetric skirt");
                check(volume(cloth, p) > .075f, "folded skirt");
            }
        }
    }
    const Offset thigh{.19f, hip - .20f, -.03f}, knee{.19f, hip - .45f, -.03f};
    check(cloth.at(thigh).x + .005f >= field.at(thigh).x, "tight thigh");
    check(cloth.at(knee).x >= cloth.at(thigh).x - .018f, "skirt pinched at knee");
}

void sweep(int body, int mask) {
    const auto sign = [=](int bit) { return mask & (1 << bit) ? 1.0f : -1.0f; };
    const FigureField field(body, {sign(0), sign(1), sign(2), sign(3), sign(4), sign(5), sign(6), sign(7)});
    skirt(body, field);
    check(field.at({0.19f, 0.19f, -0.05f}) == Offset{}, "shoe moved");
    check(field.at({0.51f, 1.09f, -0.21f}) == Offset{}, "hand moved");
    check(field.at({0.036f, body == 1 ? 1.70f : 1.60f, -0.14f}) == Offset{}, "eye moved");
    for (int i = 0; i <= 23; ++i) {
        for (int j = 0; j < 52; ++j) {
            for (float z : {-0.20f, -0.135f, -0.08f, -0.02f, 0.030f, 0.115f}) {
                const Offset p{0.019f * i, 0.23f + j * 0.028f, z};
                const Offset d = field.at(p), mirror = field.at({-p.x, p.y, z});
                check(d == Offset{-mirror.x, mirror.y, mirror.z} && p.x + d.x >= 0, "asymmetric seam");
                check(volume(field, p) > 0.075f, "folded surface");
            }
        }
    }
    std::vector<float> positions{0.14f, 1.08f, -0.113f, 0.2f, 1.312f, -0.071f};
    std::vector<float> normals{0, 0, -1, 1, 0, 0};
    rpc::fitField(positions, normals, field);
    for (int i : {0, 3}) {
        check(std::abs(std::hypot(normals[i], normals[i + 1], normals[i + 2]) - 1) < 1e-5, "invalid normal");
    }
}
} // namespace

int main() {
    for (int body : {1, 2}) {
        profile(body);
        for (int mask = 0; mask < 256; ++mask) sweep(body, mask);
    }
    std::puts("PASS figure | 2 bodies, 256 slider corners, skirts, seams, normals, hands, eyes and feet");
}
