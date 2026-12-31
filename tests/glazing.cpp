#include "graphics/glazing.hpp"

#include <stdexcept>

namespace {
void require(bool ok) {
    if (!ok) throw std::runtime_error("Incorrect thin-glass submission");
}

void passes() {
    std::array<rpc::StaticModel::Part, 3> parts{};
    const auto [plain, none] = rpc::Glazing::split(parts, true);
    require(plain.size() == 3 && none.empty());
    parts[1].tint.a = 64;
    parts[2].tint.a = 128;
    const auto [solid, glass] = rpc::Glazing::split(parts, true);
    require(solid.size() == 1 && glass.size() == 2 && glass.data() == &parts[1]);
    const auto [casters, skipped] = rpc::Glazing::split(parts, false);
    require(casters.size() == 1 && casters.data() == &parts[0] && skipped.empty());
    const auto [empty, hidden] = rpc::Glazing::split(glass, false);
    require(empty.empty() && hidden.empty());
}

// Scenery may be submitted several times before the windows and glasses of that view are drawn.
void mixed() {
    rpc::Glazing glazing;
    rpc::StaticModel::Part tumbler, goblet;
    rpc::SceneryMesh window{};
    std::vector<rpc::Placement> placements;
    for (float distance : {3.f, 7.f, 2.f, 6.f}) {
        placements.emplace_back(Vector3{0, 0, distance}, 0, 1);
        placements.back().rotation.x = distance == 6 ? -2.25f : 0;
        glazing.add(distance, tumbler, placements.back());
    }
    placements.clear();
    glazing.add(5, window, MatrixTranslate(0, 0, 5));
    glazing.add(4, goblet, {{0, 0, 4}, 0, 1});
    std::vector<float> depths;
    int calls = 0;
    const auto pane = [&](const auto& mesh, Matrix model) {
        require(&mesh == &window);
        depths.push_back(model.m14);
        ++calls;
    };
    const auto glass = [&](const auto& part, auto batch) {
        require(batch.size() == (&part == &goblet ? 1 : 2));
        for (const auto& item : batch) {
            require(item.rotation.x == (item.position.z == 6 ? -2.25f : 0));
            depths.push_back(item.position.z);
        }
        ++calls;
    };
    glazing.draw(placements, pane, glass);
    glazing.draw(placements, pane, glass);
    require(calls == 4 && depths == std::vector<float>{7, 6, 5, 4, 3, 2});
    require(glazing.empty() && placements.empty());
}

// A row longer than the shader's placement array needs multiple draws, in the same order.
void rows() {
    rpc::Glazing glazing;
    rpc::StaticModel::Part part;
    std::vector<rpc::Placement> scratch;
    for (int i = 1; i <= 130; ++i) glazing.add(float(i), part, {{0, 0, float(i)}, 0, 1});
    std::vector<size_t> counts;
    float next = 130;
    glazing.draw(scratch, [](const auto&, Matrix) { require(false); }, [&](const auto&, auto batch) {
        counts.push_back(batch.size());
        for (const auto& placement : batch) require(placement.position.z == next--);
    });
    require(next == 0 && counts == std::vector<size_t>{64, 64, 2});
}
} // namespace

int main() {
    passes();
    mixed();
    rows();
}
