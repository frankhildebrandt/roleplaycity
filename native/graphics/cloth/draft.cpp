#include "panels.hpp"
namespace rpc::cloth {
double scoop(double x, double y, double inside, double level, double radius) {
    double dx = x - inside + radius, dy = level - y + radius;
    return hypot(max(0., dx), max(0., dy)) + min(0., max(dx, dy)) - radius;
}
double slipped(const Vertex& v) {
    return scoop(abs(v.x), v.y, 142, .2 * v.x - 118, 70);
}
double blouse(const Vertex& v) {
    return max(abs(v.x) - 88, (2.75 * abs(v.x) - 214 - v.y) / 2.93);
}
double backEase(Vec p, double hip) {
    return .023 * fade(.234, .157, p.y - hip) * fade(.025, .098, p.y - hip) * fade(0, .039, p.z);
}
namespace {
void openings(Vertex& v, const Cut& c) {
    double s = abs(v.x), y = v.y;
    double front = scoop(s, y, c.inside, -c.front, 70), rear = scoop(s, y, c.inside, -c.back, 70);
    double arm = c.outside + (182 - c.outside) * square(clamp((25 - y) / 164, 0., 1.)) - s;
    if (c.halter()) {
        double clearance = (77 - c.inside) * fade(21, 80, y);
        double inner = c.inside + clearance, outer = c.outside + clearance;
        bool vee = c.style == "halter_v";
        front = vee ? max(s - inner, (1.69 * s - c.front - y) * .51) : scoop(s, y, inner, -c.front, 38);
        arm = outer + (183 - outer) * pow(clamp((30 - y) / 170, 0., 1.), 1.5) - s;
        double middle = 62 + .0024 * s * s, half = 6 + (.5 * (outer - inner) - 6) * fade(14, inner, s);
        rear = max(s - inner, middle + half - y);
        double tie = min(outer - s, y - middle + half);
        arm += v.back * (max(min(179 - s, -c.back - y + (vee ? .29 * s : 0)), tie) - arm);
    } else if (c.style == "crochet")
        front = scoop(s, y, c.inside, .46 * s - c.front, 28);
    else if (c.style == "bandeau_shirt")
        front = max(blouse(v), -c.front - y);
    else if (c.style == "torn") {
        front = max(slipped(v), scoop(s, y, 94, -c.front, 40));
        rear = max(slipped(v), scoop(s, y, 94, -c.back, 40));
    }
    v.neck = front + v.back * (rear - front);
    v.arm = max(arm, min(-y - 168, 214 - s));
    v.hem = y + c.drop;
    if (c.style == "gothic") v.hem += (1 - v.back) * max(0., 1 - s / 122) * 74;
    if (c.style == "torn") v.hem += .17 * v.x + 9 * abs(sin(.06 * v.x + .6));
    if (c.style == "halter_v") v.hem -= 38 * fade(50, 165, s);
    if (c.style == "crochet") v.hem += 10 * cos(v.x * .084);
    v.hem = max(v.hem, s - 227);
}
void volume(Vertex& v, const Cut& c, Vec shoulder) {
    auto [x, y, z] = v.point;
    double s = abs(v.x), angle = atan2(x, -z - .035);
    double ease = 5 + (c.ease - 5) * fade(.045, .125, hypot(abs(x) - shoulder.x, y - shoulder.y + .098));
    if (c.style == "crochet") ease += fade(-145, -270, v.y) * fade(200, 145, s) * (10 + 3 * cos(10 * angle));
    v.smooth.x *= fade(0, .045, abs(x));
    v.outer = v.point + v.smooth * (.001 * ease);
    double bridge =
        fade(.079, .032, abs(x)) * fade(-.070, -.115, z) * fade(-34, -95, v.y) * fade(-245, -181, v.y);
    v.outer.z -= max(0., .017 - (z - v.outer.z)) * bridge;
    if (c.style == "crochet") {
        double flare = fade(-145, -321, v.y) * fade(216, 152, s);
        double fall = (.011 + .005 * cos(9 * angle)) * flare;
        v.outer = v.outer + Vec{fall * sin(angle), .005 * flare * cos(6 * angle), -fall * cos(angle)};
    }
}
void recess(Vertex& v, double hip) {
    v.rest = v.point;
    v.waistHeight = (v.point.y - hip) * 1000;
    auto& [x, y, z] = v.point;
    double angle = atan2(abs(x), -z - .033);
    double taper =
        fade(.150, .049, y - hip) * fade(.29, .22, abs(x)) * (1 - .55 * exp(-square((angle - 1) / .34)));
    double back = backEase(v.point, hip);
    x *= 1 - .064 * taper;
    z -= (z + .005) * .105 * taper;
    z += back;
    v.outer.z += back;
    double inside = .36 * fade(.049, .044, y - hip);
    x *= 1 - inside;
    z -= (z + .030) * inside;
}
} // namespace
Panels Block::draft(const Cut& c) const {
    Panels p;
    p.vertices.reserve(base.vertices.size() + 4096);
    p.faces.reserve(base.faces.size() + 8192);
    p.vertices = base.vertices;
    p.faces = base.faces;
    Vec a = c.sleeve >= 1 ? elbow : shoulder, axis = (c.sleeve >= 1 ? wrist : elbow) - a;
    for (auto& v : p.vertices) {
        auto pos = v.point;
        v.x = pos.x * 175 / shoulder.x;
        v.y = (pos.y - shoulder.y) * 1000;
        v.back = fade(-.055, .008, pos.z);
        openings(v, c);
        if (c.sleeve) {
            pos.x = abs(pos.x);
            v.arm = max(1000 * ((c.sleeve - (c.sleeve >= 1)) * axis.length() - (pos - a).dot(axis.unit())),
                        190 - abs(v.x));
        }
        volume(v, c, shoulder);
    }
    for (auto edge : {&Vertex::hem, &Vertex::arm, &Vertex::neck})
        p.cut(edge, 0, Skin);
    for (double level : {49, 44, -8}) {
        for (auto& f : p.faces)
            if (f.role == Legs) f.role = Skin;
        for (auto& v : p.vertices)
            v.field = 1000 * (v.point.y - pelvis.y);
        p.cut(&Vertex::field, level, Legs, Skin);
    }
    for (auto& v : p.vertices) {
        recess(v, pelvis.y);
        if (c.style == "gothic")
            v.point = v.point + (v.rest + Vec{0, 0, .007} - v.point) *
                                    (fade(.065, .045, v.point.y - pelvis.y) * fade(-18, -10, v.hem));
        if (c.sleeve) v.arm = max(v.arm, min(-v.y - 255, 260 - abs(v.x)));
    }
    if (c.gather) {
        p.normals();
        for (auto& v : p.vertices) {
            double reach = v.arm - c.cuff;
            double sleeve = fade(191, 251, abs(v.x)) * exp(-square((reach - 43) / 52));
            v.outer = v.outer +
                      v.smooth * (.001 * c.gather * (1 + .24 * cos(.095 * reach + 34 * v.point.z)) * sleeve);
        }
    }
    if (c.binding) p.cut(&Vertex::neck, c.binding, Band);
    p.cut(&Vertex::arm, c.cuff, Band);
    p.cut(&Vertex::hem, c.hem, Stitch);
    p.design(c);
    p.fit(c);
    return p;
}
} // namespace rpc::cloth
