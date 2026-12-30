#include "graphics/clipping.hpp"

#include <cmath>
#include <stdexcept>

namespace {
void check(bool valid) {
    if (!valid) throw std::runtime_error("Incorrect clipping between layers");
}

// An upright rectangle around x = 0 at waist height. Its outer side looks towards negative z, like a chest.
rpc::WornLayer panel(int rank, float width, float height, float depth, int bone = 0, float lean = 0) {
    const float x = width / 2, low = 1 - height / 2, top = 1 + height / 2;
    return {rank,
            {{-x, low, depth - lean}, {-x, top, depth - lean}, {x, top, depth + lean}, {x, low, depth + lean}},
            {bone, bone, bone, bone},
            {0, 0, 0, 0},
            {0, 1, 2, 0, 2, 3}};
}

const std::vector<int> bones{-1, 0, 1};
constexpr Vector3 ahead{0, 0, 1};

std::vector<rpc::Crossing> look(const rpc::WornLayer& skin, const rpc::WornLayer& cloth, Vector3 view = ahead) {
    return rpc::findCrossings({skin, cloth}, bones, view);
}

// The leaning skin comes out of the cloth on one side only. The report names both layers and the place.
void crossing() {
    const auto skin = panel(0, 0.2f, 0.1f, 0, 0, 0.008f), cloth = panel(3, 0.4f, 0.4f, 0);
    const auto found = look(skin, cloth);
    check(found.size() == 1 && found[0].inner == 0 && found[0].outer == 1);
    check(found[0].place.x < -0.04f && found[0].place.x > -0.07f && std::abs(found[0].place.y - 1) < 0.003f);
    check(found[0].area > 70 && found[0].area < 90 && found[0].gap > 7 && found[0].gap <= 8.01f);
    // Nothing shows from behind, and the same layers in the right order are no fault.
    check(look(skin, cloth, {0, 0, -1}).empty());
    check(look(panel(0, 0.2f, 0.1f, 0.01f), cloth).empty());
    check(look(panel(3, 0.2f, 0.1f, 0, 0, 0.008f), panel(3, 0.4f, 0.4f, 0)).empty());
}

// A lapel far in front, a hand resting on another limb and a narrow strip along a hem belong there.
void intended() {
    const auto cloth = panel(3, 0.4f, 0.4f, 0);
    check(look(panel(0, 0.2f, 0.1f, -0.03f), cloth).empty());
    check(look(panel(0, 0.2f, 0.1f, -0.008f), cloth).empty());
    check(look(panel(0, 0.2f, 0.1f, 0, 2, 0.008f), cloth).empty());
    check(look(panel(0, 0.2f, 0.1f, 0, 1, 0.008f), cloth).size() == 1);
    check(look(panel(0, 0.2f, 0.006f, 0, 0, 0.008f), cloth).empty());
}

// The shader still moves a free hem, so its place in the bind pose proves nothing.
void loose() {
    auto cloth = panel(3, 0.4f, 0.4f, 0);
    cloth.loose.assign(4, 1);
    check(look(panel(0, 0.2f, 0.1f, 0, 0, 0.008f), cloth).empty());
}
} // namespace

int main() {
    crossing();
    intended();
    loose();
}
