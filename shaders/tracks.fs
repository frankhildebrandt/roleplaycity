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

const float SOLE = 0.0, FOOT = 1.0, TYRE = 2.0;
const float DENT = 0.0, WET = 1.0, RUBBER = 2.0, DIRT = 3.0;

#include "track_profile.glsl"

// How deep the ground is pressed in. Loose earth piles up in a rim around the edge.
float pressed(vec2 p, float chip, float pixel) {
    float edge = outline(p) + chip;
    float inside = 1.0 - smoothstep(-0.012 - pixel, 0.003 + pixel, edge);
    float rim = (edge - 0.010) / 0.008;
    return inside * 0.85 - 0.30 * exp2(-rim * rim) * (1.0 - inside);
}

// Sunlight grazes the rim. Clouds leave the hollow and the shallow pattern pressed into it.
vec3 dent(float cover, float chip, float pixel, float tread) {
    vec2 forward = lie.xy, right = vec2(-forward.y, forward.x) * sign(form.y);
    vec2 toward = vec2(dot(sun.xz, forward), dot(sun.xz, right));
    float low = length(toward), reach = 0.006;
    vec2 aside = toward / max(low, 0.001) * reach;
    float deep = 0.014 * (1.0 + 1.3 * snow);
    float slope = (pressed(spot + aside, chip, pixel) - pressed(spot - aside, chip, pixel)) * deep / (2.0 * reach);
    float direct = (1.0 - 0.9 * weather.x) * smoothstep(0.02, 0.15, sun.y);
    float lit = clamp(slope * low / max(sun.y, 0.25), -0.75, 0.6) * direct;
    vec3 hollow = mix(vec3(0.30), vec3(0.40, 0.35, 0.27), min(4.0 * snow, 1.0));
    return 1.0 + cover * (lit - hollow * tread * max(pressed(spot, chip, pixel), 0.0));
}

void main() {
    // Take derivatives before any discard. The noise stays on the ground across segments and camera moves.
    vec2 span = fwidth(spot);
    vec4 grain = texture(noiseMap, fract(2.0 * eye.xz) + 2.0 * ray.xz);
    float depth = viewDepth(texelFetch(depthMap, ivec2(gl_FragCoord.xy), 0).r, depthScale.x, depthScale.y);
    vec3 seen = ray * (depth / away);
    float above = seen.y - lie.z - lie.w * dot(seen.xz - middle, lie.xy);
    // Continue the falloff from the centre of each segment to both ends, matching Kinds.transfer.
    float film = amount;
    if (form.z == TYRE && (form.w == WET || form.w == DIRT))
        film = min(1.0, amount * exp(-spot.x * (form.w == WET ? 0.20 : 0.42)));
    float cover = film * (1.0 - smoothstep(0.022, 0.045, abs(above) - 0.0006 * depth));
    if (cover < 0.004) discard;

    float pixel = clamp(0.5 * (form.z == TYRE ? span.y : max(span.x, span.y)), 0.0005, 0.012);
    float chip = 0.008 * (grain.a - 0.5) + 0.004 * (grain.g - 0.5);
    float tread = treadContact(span);
    if (form.w == DENT) {
        finalColor = vec4(dent(cover, chip, pixel, tread), 1.0);
        return;
    }

    float edge = outline(spot) + chip;
    float grit = dot(grain.rga, vec3(0.45, 0.25, 0.30));
    vec3 tone;
    if (form.w == WET) {
        // Thin films retreat into the low spots. At a grazing angle they pick up more light from the sky.
        edge += min(0.030, 0.26 * abs(form.y)) * (1.0 - film) * (0.35 + grit);
        float grazing = 1.0 - abs(ray.y - lie.w * dot(ray.xz, lie.xy)) / max(length(ray), 0.001);
        tone = mix(vec3(0.38, 0.40, 0.44), vec3(0.66, 0.72, 0.79), smoothstep(0.32, 0.94, grazing));
        cover *= (0.78 + 0.22 * grain.a) * smoothstep(0.22, 0.56, grit + 0.20 * film);
    } else if (form.w == DIRT) {
        tone = vec3(0.75, 0.59, 0.45);
        cover *= smoothstep(0.37, 0.64, mix(grit, grain.g, 0.5) + 0.21 * film);
    } else {
        tone = vec3(0.41, 0.40, 0.40);
        cover *= (0.70 + 0.30 * grain.g) * smoothstep(0.26, 0.57, grit + 0.15 * amount) * (1.0 - 0.55 * weather.w);
    }
    float feather = form.w == RUBBER ? 0.016 : 0.004;
    cover *= (1.0 - smoothstep(-feather - pixel, pixel, edge)) * tread;
    finalColor = vec4(mix(vec3(1.0), tone, cover), 1.0);
}
