#pragma once

#include "frame.hpp"

#include <array>
#include <span>
#include <string>
#include <string_view>

namespace rpc {
// Colour one speaker's mono voice before it is placed: a wall in between, a handset, a radio or a wall loudspeaker.
class Tone {
  public:
    std::string render(std::string_view pcm, std::string_view name, float muffle);

  private:
    enum class Kind { room, phone, radio, speaker };

    struct Stage {
        float b0{1}, b1{}, b2{}, a1{}, a2{}, z1{}, z2{};
        float process(float x);
        void pass(bool high, float frequency, float q);
        void peak(float frequency, float q, float decibels);
    };

    // An unmuffled room is transparent, so a clear line of sight returns the decoded samples untouched.
    struct Chain {
        Kind kind{Kind::room};
        float muffle{}, drive{}, level{};
        std::array<Stage, 6> stages{};

        void open(Kind next, float amount);
        void process(std::span<float> samples, float target);
        bool clear() const { return kind == Kind::room && muffle == 0; }
    };

    Chain current{};
    bool started = false;
};
} // namespace rpc
