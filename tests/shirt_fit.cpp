#include "graphics/shirt_fit.hpp"

#include <stdexcept>

namespace {
void check(bool valid) {
    if (!valid) throw std::runtime_error("Incorrect fit of a covered sleeve");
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
} // namespace

int main() {
    fit(1, .363f, 1.259f, .984f);
    fit(2, .328f, 1.173f, .892f);
}
