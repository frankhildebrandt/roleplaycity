#version 330

#include "projection.glsl"
#include "skylight_grid.glsl"
uniform sampler2D texture0; // height above the block and opacity, seen from above
uniform float slice;
layout(location = 0) out vec2 sky0;
layout(location = 1) out vec2 sky1;
layout(location = 2) out vec2 sky2;
layout(location = 3) out vec2 sky3;
const int rays = 28, steps = 10;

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

// A coarse layer just below a roof stands for the air above it. Otherwise the roof would get the darkness inside.
vec4 onRoof(vec4 y, float roof) {
    return slice < fineLayers ? y : mix(y, vec4(roof + 0.5), step(y, vec4(roof)) * step(vec4(roof), y + coarse));
}

void main() {
    vec2 p = gl_FragCoord.xy * voxel;
    vec2 roof = coverAt(p);
    vec4 y = onRoof(heightOf(slice + vec4(0.0, 1.0, 2.0, 3.0)), roof.x);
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
