#pragma once

#include <raylib.h>
#include <array>
#include <memory>
#include <string>
#include <vector>

namespace rpc {
// Sparse, premultiplied pigment. Allocation follows painted area, never layer count.
class InkCanvas {
  public:
    static constexpr int side = 2048;
    bool append(const std::string& page);
    // Lay a finished canvas on top. The result equals appending both sets of layers in this order.
    void stack(const InkCanvas& top);
    void compose(Image image, const InkCanvas* draft = nullptr) const;
    bool touches(int part) const { return (parts & part) != 0; }
    void include(int part) { parts |= part; }
    void blend(int x, int y, Color ink);

  private:
    int parts = 0;
    static constexpr int edge = 32;
    using Tile = std::array<Color, edge * edge>;
    std::array<std::unique_ptr<Tile>, (side / edge) * (side / edge)> tiles{};
};
} // namespace rpc
