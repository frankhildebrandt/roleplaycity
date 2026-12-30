#include "panels.hpp"
#include <numbers>
namespace rpc::cloth {
void Block::trim(Panels& p, const Cut& c) const {
    if (c.drop >= 300 || c.loose()) {
        for (auto& f : p.faces)
            if (f.role >= 0) f.role = Cloth;
        for (auto& v : p.vertices) {
            v.field = c.drop >= 300 ? max(v.hem - 55, abs(v.x) - 222) : 1e6;
            if (c.loose()) v.field = min(v.field, max({v.arm - 52, 100 * (.28 - v.sleeve), -abs(v.x)}));
        }
        p.cut(&Vertex::field, 0, Skin);
        for (auto& v : p.vertices) {
            v.field = (v.rest.y - pelvis.y) * 1000 + 8;
            if (abs(v.field) < .35) v.point.y -= .001 * v.field;
        }
        p.cut(&Vertex::field, 0, Legs, Skin);
    }
    for (auto& v : p.vertices) {
        auto [x, y, z] = v.rest;
        if (c.sleeve) {
            double cap = fade(.111, .169, abs(x)) * fade(.259, .204, abs(x)) * fade(-167, -79, v.y) *
                         fade(.064, -.095, z);
            v.ease = Vec{-copysign(.004, x), -.009, .045} * cap;
        }
        v.ease.y +=
            .008 * clamp((abs(x) - .067) / .036, 0., 1.) * fade(.103, .078, abs(x)) * fade(35, 76, v.y);
    }
}
namespace {
void blend(Binding& a, const Binding& b, double t, double weight) {
    a.point = a.point + (b.point - a.point) * t;
    a.ease = a.ease + (b.ease - a.ease) * t;
    for (size_t i = 0; i < a.morph.size(); ++i)
        a.morph[i] = a.morph[i] + (b.morph[i] - a.morph[i]) * t;
    for (size_t i = 0; i < a.weights.size(); ++i)
        a.weights[i] += weight * (b.weights[i] - a.weights[i]);
}
Binding around(const std::vector<Binding>& ring, Vec p, double depth) {
    auto angle = [&](Vec v) { return atan2(v.x, v.z - depth); };
    double theta = angle(p);
    auto next = std::lower_bound(ring.begin(), ring.end(), theta,
                                 [&](auto& b, double t) { return angle(b.point) < t; });
    auto a = next == ring.begin() ? ring.back() : next[-1];
    auto& b = next == ring.end() ? ring.front() : *next;
    double start = angle(a.point), end = angle(b.point);
    if (theta < start) theta += 2 * std::numbers::pi;
    if (end < start) end += 2 * std::numbers::pi;
    double t = end == start ? 0 : (theta - start) / (end - start);
    blend(a, b, t, t);
    return a;
}
} // namespace
void Block::waist(Panels& p, int belt) const {
    std::erase_if(p.faces, [](auto& f) { return f.role != Skin; });
    for (auto& f : p.faces)
        f.role = Cloth;
    for (double level : {29, 21, 9}) {
        for (auto& v : p.vertices)
            v.field = 1000 * (v.point.y - pelvis.y);
        p.cut(&Vertex::field, level, Cloth);
    }
    for (auto& f : p.faces)
        f.role = Skin;
    for (auto& v : p.vertices) {
        double strength = fade(-.35, -10, v.hem);
        if (!strength) continue;
        Binding fitted = v;
        fitted.point = v.rest;
        auto [x, y, z] = v.rest;
        double h = y - pelvis.y;
        fitted.ease = {0, 0, backEase(v.rest, pelvis.y)};
        if (abs(x) < .26 && h < .136 && h >= -.010) {
            auto upper = around(rings[0], v.rest, pelvis.z);
            auto goal = around(rings.at(belt), v.rest, pelvis.z);
            double t = clamp((h - .024) / (upper.point.y - pelvis.y - .024), 0., 1.);
            blend(goal, upper, t, 0);
            double front = fade(-.064, -.127, z), angle = atan2(abs(x), pelvis.z - z);
            double pocket = fade(.30, .87, angle) * fade(1.38, 1.04, angle);
            double side = fade(1.18, 1.44, angle) * fade(2.22, 1.80, angle);
            double allowance = (.04 + .015 * front) * sin(std::numbers::pi * t) +
                               (.01 + .043 * pocket - .025 * side) * fade(.068, .030, h) -
                               .112 * fade(.030, .017, h);
            goal.point = goal.point + (goal.point - pelvis) * allowance;
            goal.point.y = y;
            blend(fitted, goal, 1 - fade(.057, .136, h) * front, .33 * fade(.130, .024, h));
        }
        fitted.point = fitted.point + fitted.ease;
        fitted.ease = v.ease;
        blend(v, fitted, strength, strength);
    }
}
} // namespace rpc::cloth
