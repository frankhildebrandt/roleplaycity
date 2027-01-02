#include "graphics/figure_shape.hpp"
#include "graphics/arm_room.hpp"
#include "graphics/hip_room.hpp"
#include "graphics/jacket_fringe.hpp"
#include "graphics/jacket_panel.hpp"
#include "graphics/lap_fit.hpp"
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
    check(rpc::shirt::hemWidth(points, {}, 1) == .22f);
}

// The hem ends at the lowest point of the trunk. A hanging sleeve never counts.
void hemRise() {
    const std::vector<float> points{0, 1.2f, .1f, .15f, 1.05f, 0, -.35f, .8f, 0};
    check(std::abs(rpc::shirt::hemRise(points, 1) - .066f) < 1e-5f);
    check(std::abs(rpc::shirt::hemRise(points, 2) - .158f) < 1e-5f);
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

// A tucked turtleneck draws the band in by half a centimetre and leaves the thighs alone.
void snug(int body, const rpc::shirt::Arm& arm) {
    const rpc::SnugWaist waist(body);
    const auto front = waist.at({0, arm.hip + .06f, -.15f}), side = waist.at({.15f, arm.hip + .06f, -.026f});
    check(front.x == 0 && front.z > .005f && front.z < .006f && side.x < -.005f && side.z == 0);
    check(waist.at({.1f, arm.hip - .10f, .05f}) == rpc::Offset{} && waist.at({0, arm.hip, -.026f}) == rpc::Offset{});
}

// The open waistband draws the body in, but neither its seam with the trunk nor the legs.
void rolled(int body, const rpc::shirt::Arm& arm) {
    const rpc::RolledWaist waist(body);
    const auto side = waist.at({.16f, arm.hip + .02f, -.005f});
    check(side.x < -.014f && side.x > -.016f && side.z == 0);
    check(waist.at({.15f, arm.hip + .1386f, .05f}) == rpc::Offset{} && waist.at({.15f, arm.hip - .10f, .05f}) == rpc::Offset{});
}

// A loose shirt ends above the hem of a jacket at the side. Its front keeps the cut length.
void hem(int body, float hip) {
    const std::vector<float> shirt{.15f, hip + .02f, 0, -.15f, hip + .02f, 0, .02f, hip + .02f, -.12f};
    auto cloth = shirt;
    rpc::tuckShirt(cloth, body, {.sleeve = 1.86f, .shirt = true});
    check(std::abs(cloth[1] - shirt[1] - .016f) < 1e-4f && cloth[1] == cloth[4] && cloth[7] == shirt[7]);
    cloth = shirt;
    rpc::tuckShirt(cloth, body, {.sleeve = 1.86f, .shirt = true, .cropped = true});
    check(cloth[1] == shirt[1]);
}

// Under a vest the sleeve hangs outside the armhole. Its cloth stays clear of the skin sewn beneath it.
void vestSleeve(int body, const rpc::shirt::Arm& arm) {
    const std::vector<float> point{arm.shoulder.x + .035f, arm.shoulder.y - .10f, arm.shoulder.z};
    const std::vector<float> hanging{point[0] + .03f, point[1], point[2]};
    auto cloth = hanging, skin = point;
    rpc::tuckShirt(cloth, body, {.sleeve = -1, .shirt = true});
    check(cloth == hanging);
    cloth = point;
    rpc::tuckShirt(cloth, body, {.sleeve = -1, .shirt = true});
    rpc::tuckShirt(skin, body, {.sleeve = -1, .shirt = true, .skin = true});
    check(std::hypot(cloth[0] - skin[0], cloth[1] - skin[1]) > .0005f);
}

// The jacket presses the shirt and its skin onto one section. The skin ends inside the cloth, the bare arm stays.
void skin(int body, const rpc::shirt::Arm& arm) {
    const float waist = arm.shoulder.y - .30f, blades = arm.shoulder.y - .10f;
    const std::vector<float> trunk{.19f, waist, -.03f, -.19f, waist, -.03f, .03f, blades, .12f,
                                   arm.elbow.x, arm.elbow.y, arm.elbow.z + .04f};
    for (float sleeve : {-1.f, 1.32f, 1.86f}) {
        auto cloth = trunk, bare = trunk;
        rpc::tuckShirt(cloth, body, {.sleeve = sleeve, .shirt = true});
        rpc::tuckShirt(bare, body, {.sleeve = sleeve, .shirt = true, .skin = true});
        check(bare[0] < cloth[0] - .002f && bare[0] > cloth[0] - .006f && bare[0] == -bare[3]);
        check(bare[8] < cloth[8] - .002f && bare[8] > cloth[8] - .006f);
        check(std::equal(bare.begin() + 9, bare.end(), trunk.begin() + 9));
    }
}

// Inside a short jacket sleeve an undershirt is drawn in. Past the cuff it keeps clear of the bare forearm.
void cuff(int body, const rpc::shirt::Arm& arm) {
    const auto at = [&](float t, float radius) {
        const auto p = arm.shoulder + (arm.elbow - arm.shoulder) * t;
        std::vector<float> cloth{p.x, p.y, p.z - radius};
        rpc::tuckShirt(cloth, body, {.sleeve = .68f});
        return p.z - cloth[2];
    };
    check(at(.50f, .055f) < .035f);
    check(std::abs(at(.72f, .055f) - .055f) < 1e-5f);
    check(at(.72f, .080f) < .075f && at(.72f, .080f) > .059f);
}

// The side of a hood lies down under a jacket collar. A plain shoulder and the neck keep their height.
// A hood worn over the head keeps its sides.
void hood(int body, const rpc::shirt::Arm& arm) {
    const float y = arm.shoulder.y, slope = body == 2 ? .070f : .082f;
    std::vector<float> cloth{.12f, y + slope + .025f, .03f, .12f, y + slope, .03f, .05f, y + .10f, .03f};
    const auto loose = cloth;
    rpc::tuckShirt(cloth, body, {.sleeve = 1.86f, .shirt = true});
    check(cloth[1] < y + slope + .006f && cloth[1] >= cloth[4]);
    check(std::abs(cloth[4] - loose[4] + .008f) < .0021f && cloth[7] == loose[7]);
    auto worn = loose;
    worn.insert(worn.end(), {0, y + .35f, .03f});
    rpc::tuckShirt(worn, body, {.sleeve = 1.86f, .shirt = true});
    check(worn[1] > loose[1] - .009f);
}

// The skin of a loose top ends behind the flattened waistband, but the trunk above it and the wrists keep their shape.
void waistSkin(int body, const rpc::shirt::Arm& arm) {
    const std::vector<float> point{.20f, arm.hip + .05f, -.026f, .20f, arm.hip + .15f, -.026f,
                                   .43f, arm.hip + .05f, -.15f};
    auto band = point, skin = point;
    rpc::flattenWaist(band, body);
    rpc::flattenWaist(skin, body, rpc::shirt::inset);
    check(skin[0] < band[0] - .003f && skin[0] > band[0] - .008f);
    check(std::equal(skin.begin() + 3, skin.end(), point.begin() + 3));
}

// Build an upright ring of cloth around the hips, closed or open in front like a jacket.
rpc::HipRoom ring(int body, float hip, float radius, bool lining, std::vector<float>& points,
                  bool skirt = false) {
    constexpr int n = 48;
    std::vector<unsigned short> faces;
    for (int i = 0; i < n; ++i) {
        const float a = 2 * std::numbers::pi_v<float> * i / n, x = radius * std::cos(a), z = radius * std::sin(a) - .026f;
        points.insert(points.end(), {x, hip + .10f, z, x, hip - .12f, z});
        if (lining && std::sin(a) < -.9f) continue;
        const int b = 2 * i, c = 2 * ((i + 1) % n);
        for (int v : {b, b + 1, c, c, b + 1, c + 1}) faces.push_back(static_cast<unsigned short>(v));
    }
    return {body, points, faces, lining, skirt};
}

// Wide trousers push a jacket out by their overlap and the clearance. Narrow ones leave its cut alone.
void trousers(int body, float hip) {
    std::vector<float> wide, narrow, first, second;
    const auto loose = ring(body, hip, .20f, false, wide), slim = ring(body, hip, .15f, false, narrow);
    auto pushed = ring(body, hip, .19f, true, first), still = ring(body, hip, .19f, true, second);
    pushed.settle(loose);
    still.settle(slim);
    const auto move = pushed.at({.19f, hip, -.026f});
    check(move.x > .012f && move.x < .017f && move.y == 0 && std::abs(move.z) < 1e-4f);
    check(std::abs(pushed.at({-.19f, hip, -.026f}).x + move.x) < 1e-3f && pushed.side() >= move.x);
    check(pushed.at({.19f, hip + .22f, -.026f}).x == 0);
    check(still.side() == 0 && still.at({.19f, hip, -.026f}).x == 0);
}

// A skirt gets more room towards its hem than trousers of the same width. The arms beside it do not count.
void skirts(int body, float hip) {
    std::vector<float> cloth, sleeve, first, second, third;
    const auto trousers = ring(body, hip, .20f, false, cloth), skirt = ring(body, hip, .20f, false, cloth, true);
    const auto arms = ring(body, hip, .40f, false, sleeve, true);
    auto calm = ring(body, hip, .19f, true, first), wide = ring(body, hip, .19f, true, second);
    auto free = ring(body, hip, .19f, true, third);
    calm.settle(trousers);
    wide.settle(skirt);
    free.settle(arms);
    const rpc::Offset low{.19f, hip - .08f, -.026f};
    check(wide.at(low).x > calm.at(low).x + .008f);
    check(free.side() == 0);
}

// Only the sleeve of a robe gathers around the arm. Its skirt keeps the full width.
void gathers(const rpc::shirt::Arm& arm) {
    const float x = arm.shoulder.x + .15f;
    check(rpc::shirt::gather({x, arm.hip + .20f, 0}, .16f, arm) > .7f);
    check(rpc::shirt::gather({x, arm.hip + .20f, 0}, .03f, arm) == 0);
    check(rpc::shirt::gather({x, arm.hip - .01f, 0}, .16f, arm) == 0);
}

// Build a sleeve-like tube around both shoulder joints.
rpc::ArmRoom tube(int body, const rpc::shirt::Arm& arm, float radius, bool lining) {
    constexpr int n = 48;
    std::vector<float> points;
    std::vector<unsigned short> faces;
    for (int side : {-1, 1}) {
        const int start = static_cast<int>(points.size() / 3);
        for (int i = 0; i < n; ++i) {
            const float a = 2 * std::numbers::pi_v<float> * i / n;
            const float y = arm.shoulder.y + radius * std::sin(a), z = arm.shoulder.z + radius * std::cos(a);
            points.insert(points.end(), {side * (arm.shoulder.x - .12f), y, z, side * (arm.shoulder.x + .06f), y, z});
            const int b = start + 2 * i, c = start + 2 * ((i + 1) % n);
            for (int v : {b, b + 1, c, c, b + 1, c + 1}) faces.push_back(static_cast<unsigned short>(v));
        }
    }
    return {body, points, faces, lining};
}

// A vest lies down behind the shoulder up to the clearance. Its chest, the neck and a close fit stay put.
void shoulders(int body, const rpc::shirt::Arm& arm) {
    const auto shirt = tube(body, arm, .070f, false);
    auto loose = tube(body, arm, .095f, true), close = tube(body, arm, .074f, true);
    loose.settle(shirt);
    close.settle(shirt);
    const rpc::Offset back{arm.shoulder.x, arm.shoulder.y, arm.shoulder.z + .095f};
    const auto move = loose.at(back);
    check(move.x == 0 && std::abs(move.y) < 1e-3f && move.z < -.015f && move.z > -.020f);
    check(std::abs(loose.at({-back.x, back.y, back.z}).z - move.z) < 1e-3f);
    check(loose.at({back.x, back.y, arm.shoulder.z - .095f}) == rpc::Offset{});
    check(loose.at({arm.shoulder.x - .10f, back.y, back.z}) == rpc::Offset{});
    check(close.at(back) == rpc::Offset{});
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
// Side and back seams lie inside a short shirt, while the band below the hem keeps its radius.
void ribFit() {
    const std::vector<unsigned short> faces{0, 1, 2, 1, 3, 2, 4, 5, 6, 5, 7, 6};
    auto layer = [&](float r, float hem, bool outer) {
        return rpc::RibFit(1.354f, {-.10f, hem, r, .10f, hem, r, -.10f, 1.34f, r, .10f, 1.34f, r,
                                   r, hem, -.10f, r, hem, .06f, r, 1.34f, -.10f, r, 1.34f, .06f}, faces, outer);
    };
    const auto band = layer(.13f, 1.08f, false);
    auto shirt = layer(.125f, 1.20f, true);
    shirt.cover(band, 1);
    check(shirt.at({0, 1.25f, .125f}).z > .005f);
    check(shirt.at({.125f, 1.25f, -.025f}).x > .005f);
    check(shirt.at({0, 1.14f, .125f}) == rpc::Offset{});
    auto denim = layer(.125f, 1.20f, true);
    denim.cover(band, 0);
    check(denim.at({0, 1.25f, .125f}).z > shirt.at({0, 1.25f, .125f}).z);
}

// A thin layer under an open jacket should leave only the seam clearance at the placket.
void placket() {
    auto panel = [](float depth) {
        return rpc::JacketPanel(2, {.05f, 1.10f, -depth, .14f, 1.10f, -depth,
                                    .05f, 1.32f, -depth, .14f, 1.32f, -depth}, {0, 1, 2, 1, 3, 2});
    };
    auto skin = panel(.158f), shirt = panel(.170f);
    for (float depth : {.162f, .205f}) {
        auto coat = panel(depth);
        coat.settle(&shirt, .010f, &skin);
        const float gap = depth - coat.at({.06f, 1.21f, -depth}).z - .170f;
        check(gap > .002f && gap < .006f);
    }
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

// A seated skirt sags between the thighs, rests above them, closes underneath and never turns inside out.
void lap(int body, float hip) {
    constexpr int n = 72;
    const float thigh = body == 2 ? -.129f : -.116f, outside = body == 2 ? .185f : .208f;
    std::vector<float> points, uv;
    std::vector<unsigned short> faces;
    for (int i = 0; i < n; ++i) {
        const float a = 2 * std::numbers::pi_v<float> * i / n, x = .24f * std::cos(a), z = .24f * std::sin(a) - .024f;
        points.insert(points.end(), {x, hip, z, x, hip - .38f, z});
        uv.insert(uv.end(), {-hip, -.5f * hip, -hip, -.5f * hip});
        const int b = 2 * i, c = 2 * ((i + 1) % n);
        for (int v : {b, b + 1, c, c, b + 1, c + 1}) faces.push_back(static_cast<unsigned short>(v));
    }
    const rpc::FigureField figure(body, {});
    const rpc::LapFit fit(body, hip, figure, 0, 0, points, uv, faces);
    auto rest = [&](float degrees) {
        const float a = degrees * std::numbers::pi_v<float> / 180, x = std::sin(a), z = -std::cos(a);
        const rpc::Offset p{.24f * x, hip - .30f, .24f * z - .024f};
        const auto [move, turn] = fit.at(p, {x, 0, z});
        return std::pair{p + move, rpc::Offset{x, 0, z} + turn};
    };
    const auto valley = rest(0).first, crest = rest(35).first, seat = rest(180).first;
    check(crest.z < thigh - .008f && crest.z > thigh - .030f);
    check(valley.z > crest.z + .008f && valley.z < crest.z + .040f);
    check(seat.z > 0 && std::abs(seat.x) < .002f && rest(180).second.z > .9f);
    float widest = 0;
    for (int d = 0; d <= 180; d += 5) {
        const auto [point, normal] = rest(d);
        const auto mirrored = rest(-d).first;
        check(std::abs(point.x + mirrored.x) < 1e-3f && std::abs(point.z - mirrored.z) < 1e-3f);
        check(std::abs(std::hypot(normal.x, normal.z) - 1) < .02f);
        widest = std::max(widest, point.x);
    }
    check(widest > outside + .008f && widest < outside + .110f);
    // Crossed legs share one band. It lies on the right thigh in front, on the left one underneath and stays closed.
    const auto crossed = [&](int degrees, float drop) {
        const float a = degrees * std::numbers::pi_v<float> / 180, x = std::sin(a), z = -std::cos(a);
        return fit.crossed({.24f * x, hip - drop, .24f * z - .024f}, {x, 0, z});
    };
    check(crossed(0, .30f).share == 1 && crossed(180, .30f).share == 0);
    for (const float drop : {.16f, .30f, .37f}) {
        for (int d = -180; d < 180; ++d) {
            const auto from = crossed(d, drop), to = crossed(d + 1, drop);
            check(from.share >= 0 && from.share <= 1 && std::abs(to.share - from.share) < .10f);
        }
    }
}

int main() {
    lap(1, rpc::shirt::male.hip);
    lap(2, rpc::shirt::female.hip);
    hemWidth();
    hemRise();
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
    snug(1, rpc::shirt::male);
    snug(2, rpc::shirt::female);
    rolled(1, rpc::shirt::male);
    rolled(2, rpc::shirt::female);
    hem(1, rpc::shirt::male.hip);
    hem(2, rpc::shirt::female.hip);
    vestSleeve(1, rpc::shirt::male);
    vestSleeve(2, rpc::shirt::female);
    for (const int body : {1, 2}) {
        const auto& arm = body == 2 ? rpc::shirt::female : rpc::shirt::male;
        skin(body, arm);
        cuff(body, arm);
        hood(body, arm);
        waistSkin(body, arm);
    }
    trousers(1, rpc::shirt::male.hip);
    trousers(2, rpc::shirt::female.hip);
    skirts(1, rpc::shirt::male.hip);
    skirts(2, rpc::shirt::female.hip);
    gathers(rpc::shirt::male);
    gathers(rpc::shirt::female);
    shoulders(1, rpc::shirt::male);
    shoulders(2, rpc::shirt::female);
    ribFit();
    placket();
    fringe();
}
