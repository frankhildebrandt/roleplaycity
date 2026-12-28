#version 330

#include "projection.glsl"
uniform sampler2D texture0; // height above the block and opacity, seen from above
uniform float slice;
layout(location = 0) out vec2 sky0;
layout(location = 1) out vec2 sky1;
layout(location = 2) out vec2 sky2;
layout(location = 3) out vec2 sky3;
const float voxel = 1.5, span = 144.0;
const int rays = 28, steps = 8;

vec2 coverAt(vec2 p) {
    return textureLod(texture0, renderUV(vec2(p.x, span - p.y) / span), 0.0).rg;
}

// All four slices look up the same columns. Only the ray heights and roof crossings differ.
vec4 escape(vec2 p, vec4 start, vec2 side, float rise, vec2 roof) {
    vec4 under = vec4(lessThan(start + 0.4, vec4(roof.x)));
    vec4 light = vec4(1.0), activeRay = vec4(1.0);
    float travel = 0.45;
    vec2 taps[steps];
    for (int i = 0; i < steps; ++i, travel *= 1.72)
        taps[i] = coverAt(p + side * travel);
    travel = 0.45;
    for (int i = 0; i < steps; ++i, travel *= 1.72) {
        vec2 cover = taps[i];
        vec4 height = start + rise * travel;
        vec4 blocked = vec4(lessThan(height, vec4(cover.x)));
        vec4 crossed = under * vec4(greaterThan(height, vec4(roof.x)));
        light *= 1.0 - activeRay * (crossed * roof.y + (1.0 - under) * blocked * cover.y);
        activeRay *= (1.0 - crossed) * vec4(greaterThan(light, vec4(0.04)));
        under *= blocked;
        roof = cover;
    }
    return light;
}

void main() {
    vec2 p = gl_FragCoord.xy * voxel;
    vec4 y = (slice + vec4(0.5, 1.5, 2.5, 3.5)) * voxel;
    vec2 roof = coverAt(p);
    vec4 sum = vec4(0.0);
    for (int i = 0; i < rays; ++i) {
        float radius = sqrt((float(i) + 0.5) / float(rays));
        float angle = 2.399963 * float(i);
        sum += escape(p, y, vec2(cos(angle), sin(angle)), sqrt(1.0 - radius * radius) / radius, roof);
    }
    vec4 shelter = smoothstep(0.3, 1.2, roof.x - y) * step(0.9, roof.y);
    sky0 = vec2(sum.x / float(rays), shelter.x);
    sky1 = vec2(sum.y / float(rays), shelter.y);
    sky2 = vec2(sum.z / float(rays), shelter.z);
    sky3 = vec2(sum.w / float(rays), shelter.w);
}
