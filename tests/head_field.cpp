#include "graphics/head_field.hpp"

#include <cmath>
#include <numbers>
#include <stdexcept>

namespace {
void check(bool valid) {
    if (!valid) throw std::runtime_error("Incorrect fit on a changed head");
}

// A round head of ten centimetres above a neck. Everything above the chin rises, the right side also widens.
struct Head {
    std::vector<float> skin, moves;

    Head() {
        for (int i = 0; i < 90; ++i)
            for (int k = 0; k < 180; ++k) {
                const float a = std::numbers::pi_v<float> * (i + .5f) / 90, b = std::numbers::pi_v<float> * k / 90;
                const rpc::Offset n{std::sin(a) * std::sin(b), std::cos(a), std::sin(a) * std::cos(b)};
                skin.insert(skin.end(), {.1f * n.x, 1.6f + .1f * n.y, .1f * n.z});
                const float up = n.y > -.8f ? 1.f : 0;
                moves.insert(moves.end(), {.004f * std::max(0.f, n.x) * up, .01f * up, 0});
            }
        for (float y = 1.30f; y < 1.5f; y += .005f)
            for (int k = 0; k < 60; ++k) {
                const float b = std::numbers::pi_v<float> * k / 30;
                skin.insert(skin.end(), {.05f * std::sin(b), y, .05f * std::cos(b)});
                moves.insert(moves.end(), {0, 0, 0});
            }
    }
};
} // namespace

int main() {
    const Head head;
    const rpc::HeadField field(head.skin, head.moves);
    auto close = [](float a, float b) { return std::abs(a - b) < .0003f; };
    // The skin itself, a hair above it, a brim and a tall crown take the movement below them.
    for (float r : {.1f, .102f, .115f, .16f, .3f}) {
        const auto top = field.at({0, 1.6f + r, 0}), left = field.at({-r, 1.6f, 0}), right = field.at({r, 1.6f, 0});
        check(close(top.y, .01f) && close(left.y, .01f) && close(right.y, .01f));
        check(std::abs(left.x) < .0002f && right.x > .0025f && right.x < .0042f);
    }
    // Shoulders, long hair on the back and an unchanged head stay where they are.
    check(field.at({0, 1.35f, .06f}) == rpc::Offset{} && field.at({.2f, 1.3f, 0}) == rpc::Offset{});
    const rpc::HeadField still(head.skin, std::vector<float>(head.skin.size()));
    check(still.at({0, 1.7f, 0}) == rpc::Offset{});
    // No jump between the closest skin and the lattice around it.
    auto last = field.at({.1f, 1.62f, 0});
    for (float x = .1f; x < .2f; x += .0005f) {
        const auto next = field.at({x, 1.62f, 0});
        check(std::abs(next.x - last.x) < .0002f && std::abs(next.y - last.y) < .0002f);
        last = next;
    }
}
