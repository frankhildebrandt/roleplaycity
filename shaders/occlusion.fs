#version 330

#include "projection.glsl"
#include "view_depth.glsl"
out vec4 finalColor;
uniform sampler2D depthMap;
uniform vec4 lens;          // width and height of the picture one metre away, then the shift of its centre
uniform vec2 depthScale;
uniform float focal;        // rows that one metre covers one metre away
uniform int probes;         // steps towards the sun, zero without contact shadows
uniform vec3 lightDirection;

const float HALF_PI = 1.570796, reach = 1.2, farthest = 90.0;
const int slices = 2, steps = 4;

// Return the point behind a texel of the full picture, seen from the eye.
vec3 pointAt(ivec2 texel) {
    ivec2 size = textureSize(depthMap, 0);
    texel = clamp(texel, ivec2(0), size - 1);
    vec2 screen = renderUV((vec2(texel) + 0.5) / vec2(size)) * 2.0 - 1.0;
    return vec3(screen * lens.xy + lens.zw, -1.0) * viewDepth(texelFetch(depthMap, texel, 0).r, depthScale.x, depthScale.y);
}

// The shorter step stays on the same surface when the other one crosses an edge.
vec3 shorter(vec3 before, vec3 center, vec3 after) {
    vec3 a = center - before, b = after - center;
    return abs(a.z) < abs(b.z) ? a : b;
}

vec3 normalAt(ivec2 texel, vec3 center) {
    vec3 x = shorter(pointAt(texel - ivec2(1, 0)), center, pointAt(texel + ivec2(1, 0)));
    vec3 y = shorter(pointAt(texel - ivec2(0, 1)), center, pointAt(texel + ivec2(0, 1)));
    vec3 n = normalize(cross(x, y));
    return dot(n, center) > 0.0 ? -n : n;
}

// Raise the horizon to a point nearby. Its influence fades out before the reach ends, so nothing pops.
float raised(float horizon, float low, ivec2 texel, vec3 center, vec3 view) {
    vec3 delta = pointAt(texel) - center;
    float far = length(delta);
    float weight = clamp(2.0 - 2.0 * far / reach, 0.0, 1.0);
    return max(horizon, mix(low, dot(delta, view) / max(far, 0.0001), weight));
}

// Open sky between the normal and one horizon, weighted by the cosine.
float arc(float horizon, float n) {
    return 0.25 * (cos(n) + 2.0 * horizon * sin(n) - cos(2.0 * horizon - n));
}

// Search both directions of one slice through the hemisphere for the highest obstacle.
float openSlice(ivec2 texel, vec3 center, vec3 normal, vec3 view, float angle, float shift, float radius) {
    vec2 side = vec2(cos(angle), sin(angle));
    vec3 along = vec3(renderUV(side) - renderUV(vec2(0.0)), 0.0);
    vec3 across = normalize(cross(along, view));
    vec3 level = along - view * dot(along, view);
    vec3 inside = normal - across * dot(normal, across);
    float share = length(inside);
    float n = sign(dot(level, inside)) * acos(clamp(dot(inside, view) / max(share, 0.0001), -1.0, 1.0));
    vec2 low = vec2(cos(n + HALF_PI), cos(n - HALF_PI)), horizon = low;
    for (int i = 0; i < steps; ++i) {
        float t = (float(i) + shift) / float(steps);
        ivec2 offset = ivec2(round(side * max(t * t * radius, float(i) + 1.5)));
        horizon.x = raised(horizon.x, low.x, texel + offset, center, view);
        horizon.y = raised(horizon.y, low.y, texel - offset, center, view);
    }
    float ahead = n + clamp(acos(clamp(horizon.x, -1.0, 1.0)) - n, -HALF_PI, HALF_PI);
    float behind = n + clamp(-acos(clamp(horizon.y, -1.0, 1.0)) - n, -HALF_PI, HALF_PI);
    return share * (arc(ahead, n) + arc(behind, n));
}

// Fine objects near a surface are smaller than a texel of the shadow map. Walk towards the light and look for
// something in the way that is not much thicker than the distance covered.
float contact(vec3 center, vec3 normal, float shift) {
    float facing = dot(normal, lightDirection), depth = -center.z;
    float away = probes > 12 ? 36.0 : 26.0;
    if (probes == 0 || facing <= 0.05 || depth > away) return 0.0;
    vec3 from = center + normal * (0.005 + 0.0015 * depth);
    vec2 size = vec2(textureSize(depthMap, 0));
    float shade = 0.0;
    for (int i = 0; i < probes; ++i) {
        float t = (float(i) + shift) / float(probes), travel = 0.5 * t * (0.35 + 0.65 * t);
        vec3 point = from + lightDirection * travel;
        vec2 uv = (point.xy / -point.z - lens.zw) / lens.xy * 0.5 + 0.5;
        if (point.z > -0.05 || any(greaterThan(abs(uv - 0.5), vec2(0.5)))) break;
        float behind = pointAt(ivec2(renderUV(uv) * size)).z - point.z;
        float hit = smoothstep(0.002, 0.012, behind) * (1.0 - smoothstep(0.04, 0.07 + 0.18 * travel, behind));
        shade = max(shade, hit * (1.0 - smoothstep(0.12, 0.5, travel)));
    }
    return shade * smoothstep(0.05, 0.35, facing) * (1.0 - smoothstep(away - 12.0, away, depth));
}

// Ground-truth ambient occlusion after Jimenez et al. 2016. Sixteen neighbours share the directions, and
// occlusion_blur.fs averages exactly these sixteen. Green keeps the depth for both later passes, blue the
// contact shadow.
void main() {
    ivec2 place = ivec2(gl_FragCoord.xy), texel = 2 * place;
    vec3 center = pointAt(texel);
    float depth = -center.z;
    if (depth > farthest) {
        finalColor = vec4(1.0, min(depth, 60000.0), 0.0, 1.0);
        return;
    }
    vec3 view = -normalize(center), normal = normalAt(texel, center);
    float radius = min(focal * reach / depth, 0.22 * float(textureSize(depthMap, 0).y));
    float turn = float((((place.x + place.y) & 3) << 2) + (place.x & 3)) / 16.0;
    float shift = 0.25 * float((place.y - place.x) & 3) + 0.125;
    float shade = contact(center, normal, shift);
    center += normal * 0.0015 * depth;
    float open = 0.0;
    for (int i = 0; i < slices; ++i)
        open += openSlice(texel, center, normal, view, (float(i) + turn) * 2.0 * HALF_PI / float(slices), shift, radius);
    // Four steps miss narrow gaps between them, so deepen what they found.
    open = pow(clamp(open / float(slices), 0.0, 1.0), 1.7);
    finalColor = vec4(mix(open, 1.0, smoothstep(0.6 * farthest, farthest, depth)), depth, shade, 1.0);
}
