#pragma once

#ifndef RPC_GPU
#include <external/glad.h>
#endif
#include <raylib.h>
#include <raymath.h>

#include <algorithm>
#include <array>
#include <cstddef>
#include <cstring>
#include <span>

namespace rpc {
inline constexpr int contactLimit = 32, cascadeCount = 3, frontLimit = 8;
enum UniformSlot : unsigned int { frameSlot, lampSlot };

// Mirrors the std140 block in shaders/frame.glsl. Vectors of three are followed by a scalar.
struct Frame {
    float16 viewProjection;
    std::array<float16, cascadeCount> shadowMatrix;
    std::array<Vector4, cascadeCount> cascade;
    Vector3 origin;
    float time;
    Vector3 eye;
    float fogDistance;
    Vector3 sun;
    float cloudShade;
    Vector4 skySun, weather;     // around the viewer
    Vector2 reflectionPlane;
    int contactCount, pass;
    Vector4 skylight;
    float linearTarget, emission, polish, haloFade;
    float16 previousView;
    Vector2 jitter;
    float previousTime, tracking;
    float skinDepth, mirrors, penumbra, windowGlow;
    alignas(sizeof(Vector4)) std::array<Vector4, 2> glass;
    alignas(sizeof(Vector4)) std::array<Vector4, 2> billowView;
    Vector4 storm;
    float relief, baseThunder;
    int frontCount;
    float ripples;
    alignas(sizeof(Vector4)) Vector4 baseWeather;
    Vector4 duskGlow{0.55f, 0.16f, 0.03f, 0}, afterglow;
    std::array<Vector4, 3 * frontLimit> front;
    alignas(sizeof(Vector4)) std::array<Vector4, 2 * contactLimit> contact;
    alignas(sizeof(Vector4)) Vector4 seaWeather;
    int seaFronts;
    float rainbow, milky, snow;
    alignas(sizeof(Vector4)) Vector4 moon;
    alignas(sizeof(Vector4)) float raindrops;
    float windowDay = 0;
    alignas(sizeof(Vector2)) Vector2 heat{};
    alignas(sizeof(Vector4)) float folds{};
    float neon{};
    alignas(sizeof(Vector4)) std::array<Vector4, 2> trodden{};
    Vector4 wakes{};

    // Unless somebody places the moon, it is full and stands opposite the sun.
    void setSun(Vector4 toSun) {
        skySun = toSun;
        moon = {-toSun.x, -toSun.y, -toSun.z, 1};
        milky = 0;
    }

    // Without weather fronts every place shares the weather of the viewer. The air stays cool until heat() follows.
    void setWeather(Vector4 here, float thunder) {
        weather = baseWeather = seaWeather = here;
        storm = {0, 0, 0, thunder};
        baseThunder = thunder;
        frontCount = seaFronts = 0;
        rainbow = snow = 0;
        heat = {};
        setMood({0.55f, 0.16f, 0.03f, 0}, {}, 0);
    }
    // The light of the hour from games/linden/environment/mood.lua. The one above is the same on all days.
    void setMood(Vector4 glow, Vector4 after, float flakes) {
        duskGlow = glow;
        afterglow = after;
        ripples = flakes;
    }
    // The weather between the fronts and twelve numbers for each one of them. They always shape the sea, and the rest
    // of the picture only when it shows them.
    void setFronts(Vector4 between, float thunder, std::span<const float> numbers, bool shown) {
        seaWeather = between;
        seaFronts = int(std::min(numbers.size(), front.size() * 4) / 12);
        std::memcpy(front.data(), numbers.data(), seaFronts * 12 * sizeof(float));
        if (!shown) return;
        baseWeather = between;
        baseThunder = thunder;
        frontCount = seaFronts;
    }
};
static_assert(offsetof(Frame, contact) % sizeof(Vector4) == 0 && sizeof(Frame) % sizeof(Vector4) == 0);

#ifndef RPC_GPU
// Every program reads the same block, so a pass uploads its camera and light only once.
class FrameBlock {
  public:
    FrameBlock() { glGenBuffers(1, &buffer); }
    FrameBlock(const FrameBlock&) = delete;
    FrameBlock& operator=(const FrameBlock&) = delete;
    ~FrameBlock() { glDeleteBuffers(1, &buffer); }

    void upload(const Frame& frame) const {
        glBindBuffer(GL_UNIFORM_BUFFER, buffer);
        glBufferData(GL_UNIFORM_BUFFER, sizeof(Frame), &frame, GL_STREAM_DRAW);
        glBindBufferBase(GL_UNIFORM_BUFFER, frameSlot, buffer);
    }

  private:
    unsigned int buffer = 0;
};
#endif
} // namespace rpc
