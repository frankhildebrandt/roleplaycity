#pragma once

#include <algorithm>
#include <cmath>
#include <functional>
#include <stdexcept>

namespace fixture {
// Clang's vector types let this CPU test execute the same swizzles and arithmetic as the shader.
using vec2 = float __attribute__((ext_vector_type(2)));
using vec3 = float __attribute__((ext_vector_type(3)));
using vec4 = float __attribute__((ext_vector_type(4)));

inline void check(bool valid, const char* message) {
    if (!valid) throw std::runtime_error(message);
}

inline float dot(vec3 a, vec3 b) {
    return a.x * b.x + a.y * b.y + a.z * b.z;
}

inline vec3 unit(vec3 v) {
    return v / std::sqrt(dot(v, v));
}

struct LampProbe {
    struct Light {
        vec3 position{};
        float place = 76;
    } lamp[1];
    vec3 origin{}, offset{};
    int lampShadow = 128, taps = 0;
    bool metal = true;
    std::function<float(vec3)> hit;

  private:
    static float mix(float a, float b, float t) { return a + t * (b - a); }
    static float smoothstep(float a, float b, float x) {
        float t = std::clamp((x - a) / (b - a), 0.f, 1.f);
        return t * t * (3 - 2 * t);
    }
    static vec2 smoothstep(float a, float b, vec2 v) {
        return {smoothstep(a, b, v.x), smoothstep(a, b, v.y)};
    }
    static vec3 smoothstep(float a, float b, vec3 v) {
        return {smoothstep(a, b, v.x), smoothstep(a, b, v.y), smoothstep(a, b, v.z)};
    }
    static float mod(float x, float y) { return std::fmod(x, y); }
    static float floor(float x) { return std::floor(x); }
    static float min(float a, float b) { return std::min(a, b); }
    static float max(float a, float b) { return std::max(a, b); }
    static vec3 max(vec3 a, vec3 b) { return {max(a.x, b.x), max(a.y, b.y), max(a.z, b.z)}; }
    static float abs(float x) { return std::abs(x); }
    static vec2 abs(vec2 v) { return {abs(v.x), abs(v.y)}; }
    static vec3 abs(vec3 v) { return {abs(v.x), abs(v.y), abs(v.z)}; }
    static float clamp(float x, float a, float b) { return std::clamp(x, a, b); }
    static vec2 clamp(vec2 v, float a, float b) { return {clamp(v.x, a, b), clamp(v.y, a, b)}; }
    static vec2 pair(float a) { return {a, a}; }
    static vec2 pair(float a, float b) { return {a, b}; }
    static vec4 coordinates(vec2 uv, float face, float ref) { return {uv.x, uv.y, face, ref}; }

    vec2 renderUV(vec2 uv) const { return {uv.x, metal ? 1 - uv.y : uv.y}; }
    vec2 textureSize(int side, int) const { return pair(12.f * side); }

    // Invert LampShadows::clip at the texel centre, quantise the hit to D16 and compare before filtering.
    float texture(int side, vec4 p) {
        ++taps;
        int tile = int(lamp[0].place), face = int(p.z), axis = face / 2;
        check(tile >= 0 && tile < 144 && face >= 0 && face < 6 && p.z == face, "Wrong cube or layer");
        check(p.w >= 0 && p.w <= 1, "Invalid reference depth");
        vec2 at = p.xy * (12 * side) - 0.5f - pair(tile % 12, tile / 12) * side;
        check(at.x >= 0 && at.y >= 0 && at.x < side - 1 && at.y < side - 1, "Footprint left the lamp tile");
        const auto compare = [&](int x, int y) {
            vec3 d{};
            d[axis] = face % 2 ? -1 : 1;
            d[(axis + 1) % 3] = -d[axis] * ((2 * x + 1.f) / side - 1);
            d[(axis + 2) % 3] = (metal ? -1 : 1) * ((2 * y + 1.f) / side - 1);
            float t = hit(d);
            float stored =
                t < 0.5f || t >= 32 ? 1 : std::round(65535 * (32.f / 31.5f) * (1 - 0.5f / t)) / 65535;
            return float(p.w <= stored);
        };
        int x = int(at.x), y = int(at.y);
        float lo = mix(compare(x, y), compare(x + 1, y), at.x - x);
        float hi = mix(compare(x, y + 1), compare(x + 1, y + 1), at.x - x);
        return mix(lo, hi, at.y - y);
    }

#define vec2(...) pair(__VA_ARGS__)
#define vec4(...) coordinates(__VA_ARGS__)
#include "../shaders/lamp_shadow.glsl"
#undef vec4
#undef vec2

  public:
    float sample(vec3 ray, vec3 n, float distance = 1.7f) {
        origin = lamp[0].position + (ray + vec3{0, 0, distance});
        offset = ray - (origin - lamp[0].position);
        vec3 toLamp = lamp[0].position - (origin + offset);
        taps = 0;
        float open = lampOpen(0, n, dot(toLamp, toLamp), lampView());
        check(open >= 0 && open <= 1, "Invalid shadow visibility");
        return open;
    }

    // Original single lookup for the horizontal table on face -Y, away from its borders.
    float before(vec3 ray) {
        taps = 0;
        float depth = -ray.y - (0.03f - 0.02f * ray.y);
        vec2 uv = renderUV(ray.zx / depth * 0.5f + 0.5f);
        int tile = int(lamp[0].place);
        float ref = 0.5f + 0.5f * (32.5f - 32.f / (0.99f * depth - 0.02f)) / 31.5f;
        return texture(lampShadow, coordinates((pair(tile % 12, tile / 12) + uv) / 12.f, 3, ref));
    }
};
} // namespace fixture
