#pragma once

#include <algorithm>
#include <cmath>

// The few GLSL types and functions that shader files need to run their own source in a CPU test.
namespace glsl {
struct vec2 {
    float x = 0, y = 0;
    vec2() = default;
    explicit vec2(double v) : x(float(v)), y(float(v)) {}
    vec2(double x, double y) : x(float(x)), y(float(y)) {}
};

struct vec3 {
    union { float x = 0, r; };
    union { float y = 0, g; };
    union { float z = 0, b; };
    vec3() = default;
    explicit vec3(double v) : vec3(v, v, v) {}
    vec3(double x, double y, double z) : x(float(x)), y(float(y)), z(float(z)) {}
};

struct vec4 {
    union { float x = 0, r; };
    union { float y = 0, g; };
    union { float z = 0, b; };
    union { float w = 0, a; };
    vec4() = default;
    explicit vec4(double v) : vec4(v, v, v, v) {}
    vec4(double x, double y, double z, double w) : x(float(x)), y(float(y)), z(float(z)), w(float(w)) {}
    vec4(vec3 v, double w) : vec4(v.x, v.y, v.z, w) {}
};

inline vec2 operator+(vec2 a, vec2 b) { return {a.x + b.x, a.y + b.y}; }
inline vec2 operator*(vec2 a, double s) { return {a.x * s, a.y * s}; }
inline vec2 operator*(double s, vec2 a) { return a * s; }
inline vec2& operator+=(vec2& a, vec2 b) { return a = a + b; }

inline vec3 operator+(vec3 a, vec3 b) { return {a.x + b.x, a.y + b.y, a.z + b.z}; }
inline vec3 operator-(vec3 a, vec3 b) { return {a.x - b.x, a.y - b.y, a.z - b.z}; }
inline vec3 operator*(vec3 a, vec3 b) { return {a.x * b.x, a.y * b.y, a.z * b.z}; }
inline vec3 operator*(vec3 a, double s) { return {a.x * s, a.y * s, a.z * s}; }
inline vec3 operator*(double s, vec3 a) { return a * s; }
inline vec3 operator/(vec3 a, double s) { return a * (1 / s); }
inline vec3 operator-(vec3 a, double s) { return a - vec3(s); }
inline vec3& operator/=(vec3& a, double s) { return a = a / s; }

inline vec4 operator+(vec4 a, vec4 b) { return {a.x + b.x, a.y + b.y, a.z + b.z, a.w + b.w}; }
inline vec4 operator*(vec4 a, double s) { return {a.x * s, a.y * s, a.z * s, a.w * s}; }
inline vec4 operator*(double s, vec4 a) { return a * s; }
inline vec4 operator-(vec4 a, double s) { return a + vec4(-s); }

inline float dot(vec2 a, vec2 b) { return a.x * b.x + a.y * b.y; }
inline float dot(vec3 a, vec3 b) { return a.x * b.x + a.y * b.y + a.z * b.z; }
inline vec3 cross(vec3 a, vec3 b) { return {a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x}; }
template <class T> float length(T v) { return std::sqrt(dot(v, v)); }
template <class T> T normalize(T v) { return v * (1 / length(v)); }

inline float fract(float v) { return v - std::floor(v); }
inline vec3 fract(vec3 v) { return {fract(v.x), fract(v.y), fract(v.z)}; }
inline vec3 floor(vec3 v) { return {std::floor(v.x), std::floor(v.y), std::floor(v.z)}; }
inline float max(double a, double b) { return float(a > b ? a : b); }
inline float min(double a, double b) { return float(a < b ? a : b); }
inline vec3 max(vec3 a, double b) { return {max(a.x, b), max(a.y, b), max(a.z, b)}; }
inline float clamp(double v, double low, double high) { return float(std::clamp(v, low, high)); }
inline float smoothstep(double from, double to, double v) {
    const double t = std::clamp((v - from) / (to - from), 0.0, 1.0);
    return float(t * t * (3 - 2 * t));
}
} // namespace glsl
