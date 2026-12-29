#pragma once

#include "frame.hpp"

#include <array>
#include <memory>
#include <string>
#include <vector>

namespace rpc {
// One overlap buffer per speaker. All talkers share a read-only measurement table.
class Binaural {
  public:
    static std::unique_ptr<Binaural> open();
    std::string render(std::string_view pcm, float gain, double azimuth, double elevation);

  private:
    static constexpr int taps = 140;
    using Filter = std::array<float, 2 * taps>;
    static const std::vector<float>& bank();
    static Filter response(double azimuth, double elevation);
    Filter current{};
    std::array<float, 2 * (taps - 1)> tail{};
    float volume = 0;
    bool started = false;
};
} // namespace rpc
