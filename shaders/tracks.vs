#version 330

#include "frame.glsl"
#include "projection.glsl"
#include "sea_waves.glsl"
// Four vectors for each mark: place and yaw; length, width, shape and matter; rise of the ground, strength, life and
// time of birth; height above water, beach exposure, openness to rain and falloff. See native/graphics/marks.hpp.
layout(std140) readonly buffer Marks {
    vec4 marks[];
};
uniform sampler2D noiseMap;
out vec2 spot;              // metres along and across the mark
out vec3 ray;               // from the eye to the ground
out float away;             // metres along the view axis
flat out vec4 form;
flat out vec4 lie;          // forward direction, height of the plane and its rise
flat out vec2 middle;
flat out float amount;
flat out float falloff;

// Tell whether a wave has run over the mark since it is there. Half a cycle after its start each one is at its highest.
bool washed(vec3 place, float above, float exposure, float age) {
    if (exposure <= 0.0) return false;
    float cycle = surfCycle(place.xz, 0.0), number = floor(cycle), top = surfTop(weatherAtSea(place.xz), exposure);
    int waves = int(min(age / SURF_PERIOD + 1.0, 12.0));
    vec3 cloud;
    cloud.x = textureLod(noiseMap, fract(place.xz * 0.013), 0.0).a;
    for (int i = 0; i <= waves; ++i) {
        float wave = number - float(i), since = cycle - wave - 0.54;
        if (since < 0.0 || since > age / SURF_PERIOD) continue;
        vec2 shift = surfShift(wave);
        cloud.y = textureLod(noiseMap, fract(place.xz * 0.043) + shift, 0.0).r;
        cloud.z = textureLod(noiseMap, fract(place.xz * 0.011) - shift, 0.0).r;
        if (surfPeak(wave, top, cloud) > above) return true;
    }
    return false;
}

void main() {
    vec4 place = marks[4 * gl_InstanceID], look = marks[4 * gl_InstanceID + 1];
    vec4 state = marks[4 * gl_InstanceID + 2], water = marks[4 * gl_InstanceID + 3];
    float age = time - state.w, rest = 1.0 - clamp(age / max(state.z, 0.001), 0.0, 1.0);
    amount = state.y * (1.0 - smoothstep(24.0, 32.0, length(place.xyz - eye)));
    falloff = water.w;
    if (look.w == 1.0) amount *= rest * (1.0 - water.z * smoothstep(0.10, 0.45, weather.w));
    else amount *= smoothstep(0.0, 0.3, rest);
    if (age < 0.0 || amount <= 0.0 || washed(place.xyz, water.x, water.y, age)) {
        gl_Position = vec4(2.0, 2.0, 2.0, 1.0);
        gl_ClipDistance[0] = 1.0;
        spot = middle = vec2(0.0);
        ray = vec3(0.0);
        away = 1.0;
        form = lie = vec4(0.0);
        return;
    }
    // Leave room for the crushed rim around a dent. Tyre marks have to end exactly where the next one begins.
    float rim = look.w == 0.0 ? 0.035 : 0.004;
    vec2 corner = vec2(gl_VertexID & 1, gl_VertexID >> 1) * 2.0 - 1.0;
    spot = corner * (0.5 * vec2(look.x, abs(look.y)) + vec2(look.z == 2.0 ? 0.0 : rim, rim));
    vec2 forward = -vec2(sin(place.w), cos(place.w)), right = vec2(-forward.y, forward.x);
    middle = place.xz - eye.xz;
    form = look;
    lie = vec4(forward, place.y - eye.y, state.x);
    vec2 at = middle + forward * spot.x + right * spot.y;
    ray = vec3(at.x, lie.z + state.x * spot.x, at.y);
    away = dot(vec3(viewProjection[0][3], viewProjection[1][3], viewProjection[2][3]), ray);
    if (look.y < 0.0) spot.y = -spot.y;
    gl_Position = viewProjection * vec4(ray + eye - origin, 1.0);
    gl_ClipDistance[0] = 1.0;
}
