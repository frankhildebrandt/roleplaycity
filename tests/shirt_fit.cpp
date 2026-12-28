#include "graphics/figure_shape.hpp"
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

int main() {
    fit(1, .363f, 1.259f, .984f);
    fit(2, .328f, 1.173f, .892f);
    panels(1, 1.154f);
    panels(2, 1.054f);
}
