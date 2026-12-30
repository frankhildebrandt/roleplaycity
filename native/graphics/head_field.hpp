#pragma once

#include "shape_field.hpp"

#include <array>
#include <cstddef>
#include <span>
#include <vector>

namespace rpc {
// Carry everything worn on the head along with a changed face, in metres of the bind pose. Close to the skin the
// nearest vertices decide. Farther out a coarse lattice spreads the same movement smoothly to brims and long hair.
class HeadField {
  public:
    HeadField(std::span<const float> skin, std::span<const float> moves);

    Offset at(const Offset& p) const;

  private:
    struct Sample {
        Offset point, move;
    };
    struct Box {
        Offset low;
        float cell{};
        std::array<int, 3> size{};

        Box() = default;
        Box(const Offset& from, const Offset& to, float step);
        std::array<float, 3> place(const Offset& p) const;
        std::size_t index(int x, int y, int z) const;
        std::size_t cells() const { return index(0, 0, size[2]); }
    };

    void sort(std::vector<Sample> samples);
    void spread(const std::vector<Sample>& samples);
    Offset lattice(const Offset& p) const;

    Box fine, coarse;
    std::vector<Sample> skin;
    std::vector<std::size_t> starts;
    std::vector<Offset> nodes;
    float neck{};
};
} // namespace rpc
