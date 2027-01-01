#version 330

#include "skylight_grid.glsl"
#include "window_reach.glsl"
#include "neon_light.glsl"
uniform float slice;
flat in vec4 place;
flat in vec4 light;
flat in vec4 sides;
flat in vec4 levels;
layout(location = 0) out vec4 light0;
layout(location = 1) out vec4 light1;
layout(location = 2) out vec4 light2;
layout(location = 3) out vec4 light3;

// How much of the light is left between two walls. It ends just behind a close one and fades out around a distant one.
float between(float at, vec2 walls) {
    vec2 past = (vec2(-at, at) - walls) / (0.35 + 0.3 * walls);
    return clamp(1.0 - max(past.x, past.y), 0.0, 1.0);
}

// The light fades with the square of the distance.
vec4 lightAt(vec2 ground, float rise) {
    float far2 = dot(ground, ground) + rise * rise;
    float fade = max(1.0 - far2 / (place.w * place.w), 0.0);
    float open = between(dot(ground, levels.zw), sides.xy) * between(dot(ground, vec2(-levels.w, levels.z)), sides.zw)
               * between(rise, levels.xy);
    return vec4(light.rgb * (fade * fade * open / (far2 + 0.08)), 0.0);
}

void main() {
    vec2 ground = gl_FragCoord.xy * span / glowCells - place.xz;
    vec4 rise = neonHeight(slice + vec4(0.0, 1.0, 2.0, 3.0)) - place.y;
    light0 = lightAt(ground, rise.x);
    light1 = lightAt(ground, rise.y);
    light2 = lightAt(ground, rise.z);
    light3 = lightAt(ground, rise.w);
}
