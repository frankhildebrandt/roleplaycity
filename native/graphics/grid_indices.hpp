#pragma once

#include <cstddef>
#include <cstdint>
#include <numeric>
#include <utility>
#include <vector>

namespace rpc {
// Index a grid in the middle of a triangle list. Preserve the order of ordinary triangles on both sides.
class GridIndices {
  public:
    void add(std::size_t first, int side) {
        append(first);
        const auto cells = (side - 1) * (side - 1);
        order.reserve(order.size() + 6 * cells);
        const uint32_t step = static_cast<uint32_t>(side);
        for (uint32_t row = 0; row + 1 < step; ++row) {
            for (uint32_t col = 0; col + 1 < step; ++col) {
                const auto a = static_cast<uint32_t>(first) + row * step + col;
                order.insert(order.end(), {a, a + step, a + 1, a + 1, a + step, a + step + 1});
            }
        }
        next = first + padded(side);
    }

    // Painted panes and foliage use gl_VertexID modulo three to identify the triangle's corner.
    static int padded(int side) { return (side * side + 2) / 3 * 3; }

    bool indexed() const { return !order.empty(); }
    std::size_t triangles(std::size_t vertices) const { return (order.size() + vertices - next) / 3; }

    std::vector<uint32_t> finish(std::size_t vertices) {
        if (order.empty()) return {};
        append(vertices);
        next = 0;
        return std::exchange(order, {});
    }

  private:
    void append(std::size_t end) {
        const auto start = order.size();
        order.resize(start + end - next);
        std::iota(order.begin() + start, order.end(), static_cast<uint32_t>(next));
    }

    std::vector<uint32_t> order;
    std::size_t next{};
};
} // namespace rpc
