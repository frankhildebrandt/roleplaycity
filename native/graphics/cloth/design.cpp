#include "panels.hpp"
namespace rpc::cloth {
namespace {
double curve(double x, std::initializer_list<std::pair<double, double>> points) {
    auto [a, b] = *points.begin();
    for (auto [u, v] : points) {
        if (x <= u) return x <= a ? b : b + (v - b) * (x - a) / (u - a);
        a = u;
        b = v;
    }
    return b;
}
void ladder(Panels& p) {
    for (auto& v : p.vertices) {
        double calm = fade(-196, -232, v.y) + v.back * fade(-90, -120, v.y);
        double near = min(1., calm) * fade(150, 105, abs(v.x)) * fade(-412, -384, v.y);
        v.outer = v.outer + (v.point + v.normal * .0016 - v.outer) * near;
    }
    for (int back : {0, 1})
        for (int i = 0; i < 5 + back; i++) {
            double height = (back ? -217 : -246) - 29 * i, half = back ? 72 - 4 * i : 62 - 5 * i;
            auto mark = [&] {
                for (auto& v : p.vertices) {
                    double reach = hypot(max(0., abs(v.x) - half + 8), v.y - height) - 8;
                    v.field = max(reach, 200 * ((back ? 1 - v.back : v.back) - .4));
                }
            };
            size_t count;
            do {
                count = p.vertices.size();
                mark();
                p.refine();
            } while (count != p.vertices.size());
            p.cut(&Vertex::field, 0, Skin);
            p.cut(&Vertex::field, 3, Stitch);
            for (auto& v : p.vertices)
                v.neck = min(v.neck, v.field);
        }
}
} // namespace
void Panels::design(const Cut& c) {
    const auto& style = c.style;
    if (style == "crew") {
        seam(&Vertex::hem, 22, 2.5);
        seam(&Vertex::neck, 16, 2.5);
    } else if (style == "raglan") {
        for (auto& v : vertices)
            v.field = 104 - abs(v.x) - .46 * v.y;
        seam(&Vertex::field, 0, 5);
        cut(&Vertex::field, 0, Band);
    } else if (style == "tee") {
        seam(&Vertex::hem, 15, 2);
        seam(&Vertex::neck, 17, 2);
        seam(&Vertex::arm, 15, 2);
    } else if (style == "gothic" || style == "halter_high") {
        bool stays = style == "gothic";
        if (!stays) {
            for (auto& v : vertices)
                v.field = v.y + 206 - .1 * abs(v.x) * (1 - v.back);
            seam(&Vertex::field, 0, 15, Band);
        }
        for (auto& v : vertices)
            v.field = abs(v.x) - (stays ? curve(-v.y, {{60, 112}, {190, 99}, {330, 62}, {400, 56}})
                                        : curve(-v.y, {{20, 40}, {110, 74}, {206, 66}}));
        seam(&Vertex::field, 0, stays ? 5 : 4, -4);
        for (auto& f : faces)
            if (f.role == -4) {
                int keep = 0;
                for (auto corner : f.c) {
                    auto& v = vertices[corner.id];
                    keep += stays ? v.y < -58 : v.y > -206 && v.back < .4;
                }
                f.role = keep >= 2 ? (stays ? Band : Stitch) : Cloth;
            }
    } else if (style == "bandeau_shirt") {
        for (auto& v : vertices)
            v.field = max(blouse(v), 150 * (v.back - .4));
        cut(&Vertex::field, 0, Band);
        cut(&Vertex::field, 6, Stitch);
    } else if (style == "torn") {
        tidy();
        for (auto& v : vertices)
            v.field = slipped(v);
        cut(&Vertex::field, 0, Band);
        seam(&Vertex::field, 3, 5);
    } else if (style == "crochet") {
        for (auto& v : vertices)
            v.band = max(-v.y - 206, -400.);
        seam(&Vertex::band, 0, 6);
        for (auto& v : vertices)
            v.field = max({abs(v.x) - .4 * (-v.y - 74), 150 * (v.back - .4), v.band + 3});
        cut(&Vertex::field, 0, Band);
        for (auto& v : vertices)
            if (v.band >= 0) v.field = 1000;
        seam(&Vertex::field, 0, 5);
        for (auto& v : vertices)
            v.field = -v.band;
        cut(&Vertex::field, 0, Waffle);
    } else if (style == "ladder")
        ladder(*this);
    else if (style == "halter_v") {
        for (auto& v : vertices)
            v.field = v.y + 206;
        seam(&Vertex::field, 0, 9, Band);
    } else
        throw std::invalid_argument("Unknown shirt pattern");
}
} // namespace rpc::cloth
