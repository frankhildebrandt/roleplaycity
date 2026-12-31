#pragma once

#include "photo.hpp"

#include <array>
#include <utility>

namespace rpc::photo {
// A phase covers one parity of the output. Reuse its sums before starting the next one.
class Samples {
    int width, height, stride, factor, index{};
    std::vector<std::array<uint16_t, 3>> sums;
    Frame image;

  public:
    Samples(int width, int height, int stride, int factor);
    std::pair<float, float> shift() const;
    bool add(const Frame& frame);
    int count() const { return stride * stride * factor * factor; }
    bool complete() const { return index == count(); }
    Frame take() { return complete() ? std::move(image) : Frame{}; }
};
} // namespace rpc::photo
