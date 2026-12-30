#include "graphics/figure_shape.hpp"
#include "graphics/jacket_fringe.hpp"
#include "graphics/jacket_panel.hpp"
#include "graphics/shirt_fit.hpp"
#include "graphics/waist_fit.hpp"

#include <stdexcept>

namespace {
void check(bool valid) {
    if (!valid) throw std::runtime_error("Incorrect fit under a jacket");
}

// A raised sleeve, a long cuff, a back pleat and a pinned point cannot set the hand clearance.
void hemWidth() {
    const std::vector<float> points{.21f, 1.2f, 0, -.45f, .98f, 0, .23f, .97f, .17f,
                                    .22f, 1.f, 0, -.19f, .93f, .01f, .2f, 1.08f, 0};
    std::vector<float> drape(points.size(), 0);
    check(rpc::shirt::hemWidth(points, drape, 1) == 0);
    for (int i : {0, 1, 2, 4, 5}) drape[3 * i + 1] = .25f;
    check(rpc::shirt::hemWidth(points, drape, 1) == .2f);
    check(rpc::shirt::hemWidth(points, drape, 2) == .19f);
}

// A forearm ruffle stays free below a three-quarter sleeve. The top sits still under its cuff.
void armwear(int body, const rpc::shirt::Arm& arm) {
    std::vector<float> points, fall;
    for (float t : {0.1f, 0.36f, 0.8f}) {
        auto p = arm.elbow + (arm.wrist - arm.elbow) * t;
        points.insert(points.end(), {p.x, p.y, p.z});
        fall.insert(fall.end(), {.75f, .18f, .25f});
    }
    rpc::tuckShirt(points, body, {.sleeve = 1.32f, .armwear = true}, fall);
    check(fall[0] == 128.f / 255.f && fall[1] == 0 && fall[2] == fall[0]);
    check(fall[3] > fall[0] && fall[3] < fall[6] && fall[4] > 0 && fall[4] < fall[7]);
    check(fall[6] == .75f && fall[7] == .18f && fall[8] == .25f);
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

// Keep a fitted crop over its base layer while turning a loose ruffle under the same lapel.
void crop(int body, float shoulder) {
    const std::vector<float> top{.090f, shoulder - .135f, -.159f, -.090f, shoulder - .135f, -.159f,
                                 .065f, shoulder - .180f, -.156f, .090f, shoulder - .135f, -.190f};
    for (float sleeve : {-1.f, 1.32f, 1.86f}) {
        auto cloth = top;
        rpc::tuckShirt(cloth, body, {.sleeve = sleeve, .shirt = true});
        check(std::equal(cloth.begin(), cloth.begin() + 9, top.begin()));
        check(cloth[11] > top[11] && cloth[11] < top[2]);
    }
}

// The back of a loose shirt fits under a vest and a jacket from the nape to the armhole.
// A close back keeps its cut, so a fitted top does not sink into the skin.
void yoke(int body, const rpc::shirt::Arm& arm) {
    const float nape = arm.shoulder.y, blades = nape - .10f, edge = arm.shoulder.x - .02f;
    const std::vector<float> loose{0, nape, .10f, .08f, blades, .10f, -.08f, blades, .10f, edge, nape + .02f, .085f};
    const std::vector<float> close{0, nape, .05f, .05f, blades, .055f};
    for (float sleeve : {-1.f, 1.32f, 1.86f}) {
        auto cloth = loose;
        rpc::tuckShirt(cloth, body, {.sleeve = sleeve, .shirt = true});
        check(cloth[2] < .071f && cloth[2] > .05f && cloth[5] < .093f && cloth[5] == cloth[8]);
        check(cloth[11] < .060f && cloth[11] > .03f);
    }
    auto cloth = close;
    rpc::tuckShirt(cloth, body, {.sleeve = -1, .shirt = true});
    check(cloth == close);
}

// Under a vest, a bare armhole of a dress keeps the edge it shares with the skin. A sleeve on the
// other side is eased at the underarm, and its wide shoulder sinks below the strap.
void armhole(int body, const rpc::shirt::Arm& arm) {
    const auto [x, y, z] = arm.shoulder;
    const std::vector<float> dress{x - .01f, y - .10f, z, .11f, y + .10f, 0,
                                   .01f - x, y - .10f, z, -.11f, y + .10f, 0, -x - .12f, y - .10f, z};
    auto cloth = dress;
    rpc::tuckShirt(cloth, body, {.sleeve = -1, .dress = true});
    check(std::equal(cloth.begin(), cloth.begin() + 6, dress.begin()));
    check(cloth[6] > dress[6] && cloth[7] > dress[7]);
    check(cloth[10] < y + .09f && cloth[10] > y + .06f);
}

// A bow in front and gathers at the side sink under a loose shirt. A plain waistband with its full back,
// the hanging ends below the hem and the inner cloth of the legs keep their place.
void waistband(int body, const rpc::shirt::Arm& arm) {
    const float hip = arm.hip;
    const std::vector<float> bow{0, hip + .04f, -.19f, .20f, hip + .05f, -.026f, -.20f, hip + .05f, -.026f};
    const std::vector<float> plain{0, hip + .04f, -.13f, .14f, hip + .04f, -.026f, .088f, hip + .02f, .078f,
                                   0, hip - .06f, -.19f, .05f, hip - .3f, .20f};
    auto cloth = bow;
    rpc::flattenWaist(cloth, body);
    check(cloth[2] > -.145f && cloth[2] < -.135f && cloth[3] < .166f && cloth[3] > .145f && cloth[3] == -cloth[6]);
    cloth = plain;
    rpc::flattenWaist(cloth, body);
    check(cloth == plain);
    std::vector<float> folds{-.041f, hip + .124f, .059f, .041f, hip + .124f, .059f,
                             0, hip + .008f, -.155f};
    rpc::flattenWaist(folds, body);
    check(folds[0] == -folds[3] && folds[2] == folds[5]);
    check(body == 2 ? folds[2] < .048f : folds[2] == .059f);
    check(folds[8] > -.140f && folds[8] < -.138f);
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
                         const float* strands, bool shirt) {
    std::vector<float> inside(lining, lining + n), outside(coat, coat + k);
    rpc::tuckShirt(inside, body, {.sleeve = 1.86f, .shirt = shirt, .fitted = !shirt});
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
    panel.settle(&under, shirt ? .010f : .022f);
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
    hemWidth();
    armwear(1, rpc::shirt::male);
    armwear(2, rpc::shirt::female);
    fit(1, .363f, 1.259f, .984f);
    fit(2, .328f, 1.173f, .892f);
    panels(1, 1.154f);
    panels(2, 1.054f);
    crop(1, rpc::shirt::male.shoulder.y);
    crop(2, rpc::shirt::female.shoulder.y);
    yoke(1, rpc::shirt::male);
    yoke(2, rpc::shirt::female);
    armhole(1, rpc::shirt::male);
    armhole(2, rpc::shirt::female);
    waistband(1, rpc::shirt::male);
    waistband(2, rpc::shirt::female);
    fringe();
}
