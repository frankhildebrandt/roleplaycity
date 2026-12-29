#version 330

#include "projection.glsl"
#include "tone.glsl"
in vec2 fragTexCoord;
out vec4 finalColor;            // display values, then the number of frames they hold
uniform sampler2D picture;      // the current frame, shifted by a part of a pixel
uniform sampler2D history;      // what this shader wrote in the last frame
uniform sampler2D motionMap;
uniform sampler2D depthMap;     // nearest surfaces have the largest value
uniform vec2 shift;             // of the current frame, as a share of the picture
uniform float patience;         // frames that a resting pixel collects at most
uniform bool fresh;             // the history belongs to another view

const float brisk = 3.0;        // frames that a moving pixel collects, because every new place blurs them a little
// Share of a contradiction that a resting pixel gives in to per frame. A shadow that stays shows after a few frames,
// but a leaf that a single frame missed keeps its place.
const float haste = 0.35;
// A moving pixel never collects more than this. So a resting pixel with such a short past still shows what moved on.
const float youth = brisk + 1.0;
const float restless = 2.0;     // motion.glsl marks rain and spray with a larger value

vec3 toTones(vec3 c) {
    return vec3(0.25 * c.r + 0.5 * c.g + 0.25 * c.b, 0.5 * c.r - 0.5 * c.b, 0.5 * c.g - 0.25 * c.r - 0.25 * c.b);
}

vec3 fromTones(vec3 c) {
    return vec3(c.x + c.y - c.z, c.x + c.z, c.x - c.y - c.z);
}

// Bicubic filter in five bilinear taps. A plain bilinear one would soften the picture a little in every frame.
vec4 remembered(vec2 uv) {
    vec2 size = vec2(textureSize(history, 0)), at = renderUV(uv) * size;
    vec2 center = floor(at - 0.5) + 0.5, f = at - center;
    vec2 w0 = f * (-0.5 + f * (1.0 - 0.5 * f)), w1 = 1.0 + f * f * (-2.5 + 1.5 * f);
    vec2 w2 = f * (0.5 + f * (2.0 - 1.5 * f)), w3 = f * f * (-0.5 + 0.5 * f), middle = w1 + w2;
    vec2 low = (center - 1.0) / size, high = (center + 2.0) / size, inner = (center + w2 / middle) / size;
    vec4 sum = textureLod(history, inner, 0.0) * middle.x * middle.y;
    sum += textureLod(history, vec2(inner.x, low.y), 0.0) * middle.x * w0.y;
    sum += textureLod(history, vec2(low.x, inner.y), 0.0) * w0.x * middle.y;
    sum += textureLod(history, vec2(high.x, inner.y), 0.0) * w3.x * middle.y;
    sum += textureLod(history, vec2(inner.x, high.y), 0.0) * middle.x * w3.y;
    return max(sum / (middle.x * middle.y + middle.x * (w0.y + w3.y) + middle.y * (w0.x + w3.x)), 0.0);
}

// Collect many slightly shifted frames in one picture. The neighbours of a pixel limit what the older frames may
// still show, which removes the trail behind everything that moved away.
void main() {
    ivec2 last = textureSize(picture, 0) - 1;
    vec2 size = vec2(last + 1), wide = vec2(textureSize(history, 0)) / size;
    vec2 at = renderUV(fragTexCoord + shift) * size;
    ivec2 base = ivec2(floor(at)), front = base;
    vec3 sum = vec3(0.0), mean = vec3(0.0), square = vec3(0.0), low = vec3(1e3), high = vec3(-1e3);
    float weights = 0.0, nearest = -1.0, certain = 0.0;
    for (int i = 0; i < 9; ++i) {
        ivec2 texel = base + ivec2(i % 3, i / 3) - 1, inside = clamp(texel, ivec2(0), last);
        vec3 tones = toTones(texelFetch(picture, inside, 0).rgb);
        vec2 away = (vec2(texel) + 0.5 - at) * wide;
        float weight = exp(-2.3 * dot(away, away));
        sum += weight * tones;
        weights += weight;
        certain = max(certain, weight);
        mean += tones / 9.0;
        square += tones * tones / 9.0;
        low = min(low, tones);
        high = max(high, tones);
        float depth = texelFetch(depthMap, inside, 0).r;
        if (depth > nearest) {
            nearest = depth;
            front = inside;
        }
    }
    vec3 now = sum / weights;
    // The outline of a figure moves along with the figure, not with the wall behind it.
    vec2 motion = texelFetch(motionMap, front, 0).xy;
    bool lasting = max(motion.x, texelFetch(motionMap, clamp(base, ivec2(0), last), 0).x) < restless;
    vec2 from = fragTexCoord - (lasting ? motion : vec2(0.0));
    if (fresh || any(greaterThan(abs(from - 0.5), vec2(0.5)))) {
        finalColor = vec4(fromTones(now), 1.0);
        return;
    }
    vec4 old = remembered(from);
    float travel = min(length(motion * size), 1.0), limit = lasting ? mix(patience, brisk, travel) : 1.0;
    vec3 before = toTones(old.rgb), spread = 1.25 * sqrt(max(square - mean * mean, 0.0)) + 0.002;
    vec3 lower = max(low, mean - spread), upper = min(high, mean + spread), middle = 0.5 * (lower + upper);
    vec3 beyond = abs(before - middle) / max(0.5 * (upper - lower), 0.0005);
    vec3 inside = middle + (before - middle) / max(1.0, max(beyond.x, max(beyond.y, beyond.z)));
    float young = 1.0 - smoothstep(youth, youth + 2.0, old.a);
    before = mix(before, inside, max(haste, max(travel, young)));
    float frames = min(old.a, limit), share = max(certain, 0.05) / (frames + max(certain, 0.05));
    finalColor = vec4(fromTones(mix(before, now, share)), frames + certain);
}
