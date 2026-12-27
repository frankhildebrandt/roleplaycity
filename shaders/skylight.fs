#version 330

#include "projection.glsl"
uniform sampler2D texture0; // height above the block and opacity, seen from above
uniform float slice;
out vec2 result;
const float voxel = 1.5, span = 144.0;
const int rays = 28, steps = 8;

vec2 coverAt(vec2 p) {
    return textureLod(texture0, renderUV(vec2(p.x, span - p.y) / span), 0.0).rg;
}

// Follow a ray over the height map. From under a roof it only gets out where the roof ends.
float escape(vec3 p, vec2 side, float rise, vec2 roof) {
    bool under = roof.x > p.y + 0.4;
    float light = 1.0, travel = 0.45;
    for (int i = 0; i < steps && light > 0.04; ++i, travel *= 1.72) {
        vec3 q = p + vec3(side.x, rise, side.y) * travel;
        vec2 cover = coverAt(q.xz);
        if (under && q.y > roof.x) return light * (1.0 - roof.y);
        if (cover.x > q.y) {
            if (under) roof = cover;
            else light *= 1.0 - cover.y;
        } else {
            under = false;
        }
    }
    return light;
}

// Spread the rays evenly over the light a level surface receives.
void main() {
    vec3 p = vec3(gl_FragCoord.x, slice + 0.5, gl_FragCoord.y) * voxel;
    vec2 roof = coverAt(p.xz);
    float sum = 0.0;
    for (int i = 0; i < rays; ++i) {
        float radius = sqrt((float(i) + 0.5) / float(rays));
        float angle = 2.399963 * float(i);
        sum += escape(p, vec2(cos(angle), sin(angle)), sqrt(1.0 - radius * radius) / radius, roof);
    }
    result = vec2(sum / float(rays), smoothstep(0.3, 1.2, roof.x - p.y) * step(0.9, roof.y));
}
