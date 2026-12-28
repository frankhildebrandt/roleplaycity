#include "graphics/grid_indices.hpp"

#include <algorithm>
#include <stdexcept>

namespace {
void require(bool ok) {
    if (!ok) throw std::runtime_error("Incorrect terrain triangle order");
}
} // namespace

int main() {
    rpc::GridIndices grid;
    require(grid.triangles(9) == 3 && grid.finish(9).empty());

    // A window on either side keeps the same position in its triangle.
    grid.add(6, 2);
    require(grid.triangles(15) == 5);
    require(grid.finish(15) == std::vector<uint32_t>{0, 1, 2, 3, 4, 5, 6, 8, 7, 7, 8, 9, 12, 13, 14});

    // Several patches can be separated by ordinary painted geometry.
    grid.add(0, 3);
    grid.add(12, 2);
    require(grid.triangles(18) == 11);
    const auto both = grid.finish(18);
    require(both == std::vector<uint32_t>{0, 3, 1, 1, 3, 4, 1, 4, 2, 2, 4, 5,
                                          3, 6, 4, 4, 6, 7, 4, 7, 5, 5, 7, 8,
                                          9, 10, 11, 12, 14, 13, 13, 14, 15});

    for (int side : {17, 25, 512}) {
        grid.add(0, side);
        const auto vertices = rpc::GridIndices::padded(side);
        require(vertices % 3 == 0);
        const auto indices = grid.finish(vertices);
        require(indices.size() == 6u * (side - 1) * (side - 1));
        require(*std::max_element(indices.begin(), indices.end()) == unsigned(side * side - 1));
        require(grid.triangles(0) == 0);
    }
}
