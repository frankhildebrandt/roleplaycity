#version 330

#include "frame.glsl"
#include "view_depth.glsl"
in vec2 spot;
in vec3 ray;
in float away;
flat in vec4 form;
flat in vec4 lie;
flat in vec2 middle;
flat in float amount;
out vec4 finalColor;        // what remains of the light below
uniform sampler2D depthMap;
uniform sampler2D noiseMap;
uniform vec2 depthScale;    // turns stored depth into metres

const float SOLE = 0.0, FOOT = 1.0, DENT = 0.0, WET = 1.0;

// Distance to an ellipse. Its middle and size count in lengths and widths of the mark.
float disc(vec2 p, vec2 middle, vec2 size) {
    vec2 whole = vec2(form.x, abs(form.y)), q = p - middle * whole, r = size * whole;
    float k = length(q / r);
    return k * (k - 1.0) / max(length(q / (r * r)), 0.001);
}

float melt(float a, float b, float soft) {
    float h = clamp(0.5 + 0.5 * (b - a) / soft, 0.0, 1.0);
    return mix(b, a, h) - soft * h * (1.0 - h);
}

// Distance to the edge of the mark in metres, negative inside. A foot points along x, its big toe lies towards -y.
float outline(vec2 p) {
    if (form.z != SOLE && form.z != FOOT) return abs(p.y) - 0.5 * abs(form.y);
    if (form.z == SOLE)
        return melt(disc(p, vec2(0.18, -0.04), vec2(0.32, 0.50)), disc(p, vec2(-0.32, 0.02), vec2(0.18, 0.38)), 0.035);
    float bare = melt(disc(p, vec2(0.14, -0.02), vec2(0.17, 0.46)), disc(p, vec2(-0.35, 0.02), vec2(0.15, 0.32)), 0.01);
    bare = melt(bare, disc(p, vec2(-0.08, 0.20), vec2(0.28, 0.15)), 0.02);
    bare = min(bare, disc(p, vec2(0.41, -0.30), vec2(0.085, 0.15)));
    for (int i = 0; i < 4; ++i)
        bare = min(bare, disc(p, vec2(0.42 - 0.0125 * float(i * (i + 1)), -0.07 + 0.145 * float(i)), vec2(0.05, 0.08)));
    return bare;
}

// How deep the ground is pressed in, one at the bottom. Loose earth piles up in a rim around it.
float pressed(vec2 p) {
    float edge = outline(p) + 0.006 * (texture(noiseMap, p * 3.1 + middle).r - 0.5);
    float inside = 1.0 - smoothstep(-0.012, 0.003, edge);
    float tread = form.z == FOOT ? 0.0 : 0.13 * sin(p.x * 190.0 + (form.z == SOLE ? 0.0 : 4.0 * sin(p.y * 40.0)));
    return inside * (0.85 + tread) - 0.30 * exp2(-pow((edge - 0.010) / 0.008, 2.0)) * (1.0 - inside);
}

// The side of a dent that faces the sun is brighter, the other one lies in its own shadow. Clouds leave the hollow only.
// In snow it is deeper and blue from the sky.
vec3 dent(float cover) {
    vec2 forward = lie.xy, right = vec2(-forward.y, forward.x) * sign(form.y);
    vec2 toward = vec2(dot(sun.xz, forward), dot(sun.xz, right));
    float low = length(toward), reach = 0.006;
    vec2 aside = toward / max(low, 0.001) * reach;
    float deep = 0.014 * (1.0 + 1.3 * snow);
    float slope = (pressed(spot + aside) - pressed(spot - aside)) * deep / (2.0 * reach);
    float direct = (1.0 - 0.9 * weather.x) * smoothstep(0.02, 0.15, sun.y);
    float lit = clamp(slope * low / max(sun.y, 0.25), -0.75, 0.6) * direct;
    vec3 hollow = mix(vec3(0.30), vec3(0.40, 0.35, 0.27), min(4.0 * snow, 1.0));
    return 1.0 + cover * (lit - hollow * max(pressed(spot), 0.0));
}

void main() {
    // The pixel shows the ground only when it lies in the plane of the mark. That leaves out walls, legs and railings.
    float depth = viewDepth(texelFetch(depthMap, ivec2(gl_FragCoord.xy), 0).r, depthScale.x, depthScale.y);
    vec3 seen = ray * (depth / away);
    float above = seen.y - lie.z - lie.w * dot(seen.xz - middle, lie.xy);
    float cover = amount * (1.0 - smoothstep(0.022, 0.045, abs(above) - 0.0006 * depth));
    if (cover < 0.004) discard;
    if (form.w == DENT) {
        finalColor = vec4(dent(cover), 1.0);
        return;
    }
    float pixel = fwidth(spot.y) + 0.001;
    float grit = texture(noiseMap, spot * 2.3 + middle * 0.7).r;
    if (form.w == WET) {
        // Water draws back from the edges while it dries.
        float edge = outline(spot) + 0.030 * (1.0 - amount) * (0.4 + grit);
        cover = smoothstep(pixel, -0.004 - pixel, edge) * smoothstep(0.0, 0.25, cover);
        finalColor = vec4(mix(vec3(1.0), vec3(0.38, 0.40, 0.44), cover * (0.75 + 0.25 * grit)), 1.0);
        return;
    }
    float groove = 0.75 + 0.25 * smoothstep(0.2, 0.5, abs(fract(spot.y * 24.0) - 0.5));
    cover *= smoothstep(pixel, -0.018, outline(spot)) * groove * smoothstep(0.20, 0.55, grit + 0.3 * amount);
    finalColor = vec4(mix(vec3(1.0), vec3(0.36, 0.35, 0.35), cover), 1.0);
}
