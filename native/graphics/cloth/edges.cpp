#include "panels.hpp"
#include <numbers>
#include <unordered_map>
namespace rpc::cloth {
void Panels::fit(const Cut& c) {
    for (auto& v : vertices) {
        double x = abs(v.x);
        double neck = fade(70, 5, v.neck) * fade(-265, -212, v.y);
        double arm = fade(58, 8, v.arm);
        if (c.loose()) arm *= 1 - fade(180, 218, x) * fade(.2, .84, v.sleeve);
        arm *= max(fade(-250, -190, v.y), fade(210, 250, x));
        double bind = max(arm, neck);
        if (c.drop < 300) bind = max(bind, fade(68, 4, v.hem) * fade(-350, -265, v.y) * fade(245, 196, x));
        bind *= 1 - fade(65, 27, x) * fade(-48, -105, v.y) * fade(-198, -152, v.y) * (1 - v.back);
        auto offset = v.outer - v.point;
        double excess = max(0., offset.length() - .003 * fade(320, 250, x) - c.thickness());
        v.outer = v.outer - offset.unit() * (bind * excess);
        double along = fade(167, 16, v.hem) * fade(228, 172, x);
        offset = v.outer - v.rest;
        offset.y = 0;
        excess = max(0., offset.length() - .027);
        double angle = atan2(v.rest.x, -v.rest.z - .032);
        double fold = sin(9 * angle + .008 * v.hem + .5 * cos(3 * angle));
        double tuck = along * excess * fade(0, .020, excess) * (.6 - .1 * fold);
        v.outer = v.outer - offset.unit() * tuck;
        v.outer.y -= .43 * tuck + along * max(0., v.outer.y - v.rest.y - .006) * fade(101, 42, v.waistHeight);
    }
    normals();
}
namespace {
using Ring = std::vector<Index>;
std::vector<Ring> loops(const Panels& p) {
    std::unordered_map<Edge, std::pair<Index, Index>> boundary;
    for (auto& f : p.faces)
        if (f.role >= 0)
            for (int i = 0; i < 3; i++) {
                auto e = f.edge(i);
                if (!boundary.erase(e)) boundary.emplace(e, std::pair{f[i], f[(i + 1) % 3]});
            }
    std::unordered_map<Index, Index> next;
    for (auto [_, pair] : boundary)
        if (!next.emplace(pair).second) throw std::runtime_error("Branch in cloth edge");
    std::vector<Ring> result;
    while (!next.empty()) {
        auto& ring = result.emplace_back();
        auto id = next.begin()->first;
        do {
            ring.push_back(id);
            auto to = next.at(id);
            next.erase(id);
            id = to;
        } while (id != ring.front());
    }
    return result;
}
void band(Panels& p, const Ring& start, const Ring& end, int role) {
    for (size_t i = 0; i < start.size(); i++) {
        auto j = (i + 1) % start.size();
        p.triangle(start[i], start[j], end[i], role);
        p.triangle(start[j], end[j], end[i], role);
    }
}
void fold(Panels& p, const Ring& rim, int role, double thickness, bool hem) {
    Vec axis, centre;
    for (size_t i = 0; i < rim.size(); i++) {
        auto a = p.vertices[rim[i]].outer;
        axis = axis + a.cross(p.vertices[rim[(i + 1) % rim.size()]].outer);
        centre = centre + (a - p.vertices[rim[i]].normal.unit() * thickness);
    }
    axis = axis.unit();
    centre = centre * (1. / rim.size());
    double slope = 0;
    if (hem)
        for (auto i : rim)
            slope = max(slope, p.vertices[i].smooth.dot(axis));
    double tilt = slope <= .25 ? 0 : min(std::numbers::pi / 4, asin(min(1., slope)) + std::numbers::pi / 36);
    Ring fold, inside;
    for (auto i : rim) {
        auto v = p.vertices[i];
        auto n = v.normal.unit();
        v.outer = v.outer - n * thickness;
        v.smooth = {};
        fold.push_back(p.append(v));
        auto radial = v.outer - centre;
        radial.y = 0;
        auto direction = tilt ? Vec{0, cos(tilt), 0} - radial.unit() * sin(tilt) : axis;
        v.outer = v.outer + direction * .008 - n * .002;
        inside.push_back(p.append(v));
    }
    band(p, fold, rim, role);
    band(p, inside, fold, role);
}
} // namespace
void Panels::turn(const Cut& c) {
    std::vector<bool> bound(vertices.size());
    for (auto& f : faces)
        if (f.role == Band)
            for (auto corner : f.c)
                bound[corner.id] = true;
    auto first = faces.size(), size = vertices.size();
    for (auto& rim : loops(*this)) {
        auto median = [&](double Vertex::* field) {
            std::vector<double> samples;
            for (auto i : rim)
                samples.push_back(abs(vertices[i].*field));
            std::sort(samples.begin(), samples.end());
            return .5 * (samples[(samples.size() - 1) / 2] + samples[samples.size() / 2]);
        };
        auto neck = median(&Vertex::neck), arm = median(&Vertex::arm), hem = median(&Vertex::hem);
        bool collar = neck <= min(arm, hem), bottom = hem < min(neck, arm);
        size_t bands = std::count_if(rim.begin(), rim.end(), [&](auto i) { return bound[i]; });
        int role = (collar || bottom) && bands * 2 > rim.size() ? Band : Stitch;
        if ((bottom && c.drop >= 300) || (!bottom && !collar && c.loose() && median(&Vertex::sleeve) > .5)) {
            fold(*this, rim, role, c.thickness(), bottom);
        } else {
            Ring inside;
            for (auto i : rim) {
                auto v = vertices[i];
                v.outer = v.point;
                v.smooth = {};
                inside.push_back(append(v));
            }
            band(*this, inside, rim, role);
        }
    }
    for (size_t i = first; i < faces.size(); ++i) {
        auto f = faces[i];
        auto a = vertices[f[0]].outer;
        auto normal = (vertices[f[1]].outer - a).cross(vertices[f[2]].outer - a);
        for (auto c : f.c)
            if (c.id >= size) vertices[c.id].smooth = vertices[c.id].smooth + normal;
    }
    for (size_t i = size; i < vertices.size(); i++)
        vertices[i].smooth = vertices[i].smooth.unit();
}
void Panels::cups(bool sculpted) {
    for (auto& v : vertices)
        v.field = min({v.y + 206, 150 - abs(v.x), -16 - v.y, 200 * (.4 - v.back)});
    cut(&Vertex::field, 0, Skin);
    cut(&Vertex::field, 4, Stitch);
    normals();
    // Ease the opposing normals into a single direction at the sternum.
    for (auto& v : vertices) {
        double blend = sculpted ? min(abs(v.x) / 16, 1.) : 1.;
        auto lift = v.smooth * blend + Vec{0, 0, -1} * (1 - blend);
        v.outer = v.outer + lift * .0012;
    }
    for (auto& rim : loops(*this)) {
        Ring inside;
        for (auto i : rim) {
            auto v = vertices[i];
            v.outer = v.point;
            inside.push_back(append(v));
        }
        for (size_t i = 0; i < rim.size(); ++i) {
            size_t j = (i + 1) % rim.size();
            triangle(rim[j], rim[i], inside[i], Stitch);
            triangle(rim[j], inside[i], inside[j], Stitch);
        }
    }
}
} // namespace rpc::cloth
