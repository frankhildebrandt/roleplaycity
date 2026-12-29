#include "graphics/figure_shape.hpp"
#include "graphics/jacket_fringe.hpp"
#include "graphics/jacket_panel.hpp"
#include "graphics/shirt_fit.hpp"

#include <stdexcept>

namespace {
void check(bool valid) {
    if (!valid) throw std::runtime_error("Incorrect fit under a jacket");
}

// Keep the neckline, centre print and skirt fixed while fitting the two sleeves symmetrically.
void fit(int body, float elbowX, float elbowY, float hip) {
    std::vector<float> loose{elbowX, elbowY, -.08f, -elbowX, elbowY, -.08f,
                             .023f, hip + .29f, -.16f, .233f, hip - .2f, .13f};
    auto cloth = loose;
    rpc::tuckShirt(cloth, body, {});
    check(cloth == loose);
    rpc::tuckShirt(cloth, body, {-1.f, false});
    check(cloth == loose);
    rpc::tuckShirt(cloth, body, {.sleeve = 1.86f, .fitted = true});
    check(cloth == loose);
    for (bool dress : {true, false}) {
        cloth = loose;
        rpc::tuckShirt(cloth, body, {1.86f, dress});
        check(cloth[2] > loose[2] && cloth[2] < 0);
        check(cloth[0] == -cloth[3] && cloth[1] == cloth[4] && cloth[2] == cloth[5]);
        check(std::equal(cloth.begin() + 6, cloth.end(), loose.begin() + 6));
    }
}

// Keep a corset at its natural width under a cropped jacket. A flared blouse at the
// same height must fit under both side seams, with the print in the opening untouched.
void panels(int body, float waist) {
    std::vector<float> loose{.137f, waist, -.03f, .177f, waist, -.03f, -.177f, waist, -.03f,
                             .023f, waist, -.175f, .09f, waist, -.19f, .018f, waist, .101f};
    for (float sleeve : {-1.f, 1.32f, 1.86f}) {
        auto cloth = loose;
        rpc::tuckShirt(cloth, body, {.sleeve = sleeve, .shirt = true});
        check(cloth[0] == loose[0] && cloth[2] == loose[2]);
        check(cloth[3] < .15f && cloth[3] >= .14f);
        check(cloth[3] == -cloth[6] && cloth[4] == cloth[7] && cloth[5] == cloth[8]);
        check(cloth[9] == loose[9] && cloth[11] == loose[11]);
        check(cloth[14] > -.145f && cloth[17] < .081f);
    }
}
// Free ends must stay at the yoke depth on both sides, even when the coat closes.
void fringe() {
    std::vector<float> p{0, 1, -.10f, 0, 1.1f, -.15f, 0, 1, .10f, 0, 1.1f, .14f, 0, 1, .09f};
    std::vector<float> zip(10, .032f), normals(p.size(), 1);
    rpc::hangFringe(p, zip, {-1, 0, -1, 0, 1, 0, 1, 0, 0, 0}, normals);
    check(p[2] == -.15f && p[8] == .14f && normals[1] == 0 && normals[7] == 0);
    check(std::all_of(zip.begin(), zip.begin() + 8, [](float shift) { return shift == 0; }));
    check(p[14] == .09f && zip[8] == .032f && zip[9] == .032f && normals[13] == 1);
}
} // namespace

// Run the same upper-body and figure fields as the shop's broad preset in coat_silhouettes.lua.
extern "C" void broadFit(int body, float* positions, int count) {
    const rpc::TorsoField torso({body, 2.f / 3, 2.f / 3});
    const rpc::FigureField figure(body, {.75f, .75f, .75f, .5f, 0, .75f});
    for (int i = 0; i < count; ++i) {
        float* v = positions + 3 * i;
        rpc::Offset p{v[0], v[1], v[2]};
        p = p + torso.at(p);
        p = p + figure.at(p);
        v[0] = p.x;
        v[1] = p.y;
        v[2] = p.z;
    }
}

// Sample the shipped layers in the same order as the shop, with the original vertex
// indices retained so the Python ray tests can compare the same material on both sides.
extern "C" void frontFit(int body, float bust, float* lining, int n, const unsigned short* seams, int m,
                         float* coat, int k, const unsigned short* edges, int l, float* before,
                         const float* strands) {
    std::vector<float> inside(lining, lining + n), outside(coat, coat + k);
    rpc::tuckShirt(inside, body, {.sleeve = 1.86f, .fitted = true});
    const rpc::TorsoField chest({body, 0, bust, 0, 0, 0, 0, 0, 0, 1});
    const rpc::FigureField figure(body, {});
    for (auto* layer : {&inside, &outside}) {
        for (std::size_t i = 0; i < layer->size(); i += 3) {
            float* p = &(*layer)[i];
            rpc::Offset v{p[0], p[1], p[2]};
            v = v + chest.at(v);
            v = v + figure.at(v);
            p[0] = v.x;
            p[1] = v.y;
            p[2] = v.z;
        }
    }
    std::copy(inside.begin(), inside.end(), lining);
    std::copy(outside.begin(), outside.end(), before);
    rpc::JacketPanel under(body, inside, {seams, seams + m});
    rpc::JacketPanel panel(body, outside, {edges, edges + l}, true);
    panel.settle(&under, .022f);
    for (int i = 0; i < k; i += 3) {
        float* p = &outside[i];
        p[2] += panel.at({p[0], p[1], p[2]}).z;
    }
    if (strands) {
        std::vector<float> zip(2 * k / 3), normals(k, 0);
        rpc::hangFringe(outside, zip, {strands, strands + zip.size()}, normals);
    }
    std::copy(outside.begin(), outside.end(), coat);
}

int main() {
    fit(1, .363f, 1.259f, .984f);
    fit(2, .328f, 1.173f, .892f);
    panels(1, 1.154f);
    panels(2, 1.054f);
    fringe();
}
