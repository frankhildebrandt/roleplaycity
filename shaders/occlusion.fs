#version 330

#include "projection.glsl"
#include "view_depth.glsl"
#include "view_points.glsl"
out vec4 finalColor;
uniform int probes;         // steps towards the sun, zero without contact shadows
uniform vec3 lightDirection;

const float HALF_PI = 1.570796, reach = 1.2, farthest = 90.0;
const int slices = 2, steps = 4;

// Track the horizon in x and nearby support in y. A depth jump towards the eye carries little
// weight unless a nearer sample already connected the surfaces.
vec2 raised(vec2 horizon, float low, ivec2 texel, vec3 center, vec3 view, vec3 normal) {
    vec3 delta = pointAt(texel) - center;
    float far = max(length(delta), 0.0001);
    float cosine = dot(delta, view) / far;
    float rise = smoothstep(0.08, 0.60, dot(delta, normal) / far);
    float close = max(horizon.y, rise * (1.0 - smoothstep(0.03, 0.20, far)));
    float jump = smoothstep(0.16, 0.46, delta.z - min(0.14, 7.0 * -center.z / focal));
    float weight = clamp(2.0 - 2.0 * far / reach, 0.0, 1.0);
    weight *= 1.0 - jump * max(0.0, 1.0 - 3.0 * close);
    return vec2(max(horizon.x, mix(low, cosine, weight)), close);
}

// Open sky between the normal and one horizon, weighted by the cosine.
float arc(float horizon, float n) {
    return 0.25 * (cos(n) + 2.0 * horizon * sin(n) - cos(2.0 * horizon - n));
}

// Return the visible arc and contact on both sides. A normal reconstructed across a crease
// sees two low horizons instead of one high wall and still needs their combined support.
vec2 openSlice(ivec2 texel, vec3 center, vec3 normal, vec3 view, float angle, float shift, float radius) {
    vec2 side = vec2(cos(angle), sin(angle));
    vec3 along = vec3(renderUV(side) - renderUV(vec2(0.0)), 0.0);
    vec3 across = normalize(cross(along, view));
    vec3 level = along - view * dot(along, view);
    vec3 inside = normal - across * dot(normal, across);
    float share = length(inside);
    float n = sign(dot(level, inside)) * acos(clamp(dot(inside, view) / max(share, 0.0001), -1.0, 1.0));
    vec2 low = vec2(cos(n + HALF_PI), cos(n - HALF_PI));
    vec2 left = vec2(low.x, 0.0), right = vec2(low.y, 0.0);
    for (int i = 0; i < steps; ++i) {
        float t = (float(i) + shift) / float(steps);
        ivec2 offset = ivec2(round(side * max(t * t * radius, float(i) + 1.5)));
        left = raised(left, low.x, texel + offset, center, view, normal);
        right = raised(right, low.y, texel - offset, center, view, normal);
    }
    float ahead = n + clamp(acos(clamp(left.x, -1.0, 1.0)) - n, -HALF_PI, HALF_PI);
    float behind = n + clamp(-acos(clamp(right.x, -1.0, 1.0)) - n, -HALF_PI, HALF_PI);
    float support = left.y + right.y + left.y * right.y;
    return vec2(share * (arc(ahead, n) + arc(behind, n)), support);
}

// Fine objects near a surface are smaller than a texel of the shadow map. Walk towards the light and look for
// something in the way that is not much thicker than the distance covered.
float contact(vec3 center, vec3 normal, float facing, float shift) {
    float depth = -center.z;
    float away = probes > 12 ? 36.0 : 26.0;
    if (probes == 0 || facing <= 0.05 || depth > away) return 0.0;
    float bias = 0.003 + min(0.0015 * depth, depth / focal);
    vec3 from = center + normal * bias;
    vec2 size = vec2(textureSize(depthMap, 0));
    float shade = 0.0;
    for (int i = 0; i < probes; ++i) {
        float t = (float(i) + shift) / float(probes), travel = 0.5 * t * (0.35 + 0.65 * t);
        vec3 point = from + lightDirection * travel;
        if (point.z > -0.05) break;
        vec2 uv = placeOf(point);
        vec2 margin = 0.5 - abs(uv - 0.5);
        float edge = min(margin.x, margin.y);
        if (edge <= 0.0) break;
        vec3 obstacle = pointAt(ivec2(renderUV(uv) * size));
        float behind = obstacle.z - point.z;
        float hit = smoothstep(0.002, 0.012, behind) * (1.0 - smoothstep(0.04, 0.07 + 0.18 * travel, behind));
        hit *= smoothstep(0.0, bias, dot(obstacle - center, normal)) * smoothstep(0.0, 0.025, edge);
        shade = max(shade, hit * (1.0 - smoothstep(0.12, 0.5, travel)));
        if (shade >= 0.99) break;
    }
    return shade * smoothstep(0.05, 0.35, facing) * (1.0 - smoothstep(away - 12.0, away, depth));
}

// Ground-truth ambient occlusion after Jimenez et al. 2016. Sixteen neighbours share the directions, and
// occlusion_blur.fs averages exactly these sixteen. Green keeps the depth for both later passes, blue the
// contact shadow. Alpha stores the distance to the unbiased plane scaled by focal length per half-size
// row. Its sign keeps direct shadows off faces turned away from the sun.
void main() {
    ivec2 place = ivec2(gl_FragCoord.xy), texel = max(2 * place, ivec2(1));
    vec3 center = pointAt(texel);
    float depth = -center.z;
    ivec2 size = textureSize(depthMap, 0);
    if (depth > farthest || any(lessThan(size, ivec2(3)))) {
        finalColor = vec4(1.0, min(depth, 60000.0), 0.0, 0.0);
        return;
    }
    vec3 view = -normalize(center), normal = normalAt(texel, center);
    float radius = min(focal * reach / depth, 0.22 * float(size.y));
    float turn = float((((place.x + place.y) & 3) << 2) + (place.x & 3)) / 16.0;
    float shift = 0.25 * float((place.y - place.x) & 3) + 0.125;
    float facing = dot(normal, lightDirection);
    float shade = contact(center, normal, facing, shift);
    float plane = max(0.0001, -dot(normal, center) / lens.y);
    center += normal * 0.0015 * depth;
    float open = 0.0, close = 0.0;
    for (int i = 0; i < slices; ++i) {
        float angle = (float(i) + turn) * 2.0 * HALF_PI / float(slices);
        vec2 slice = openSlice(texel, center, normal, view, angle, shift, radius);
        open += slice.x;
        close = max(close, slice.y);
    }
    // Four steps miss narrow gaps between them, so deepen what they found.
    open = pow(clamp(open / float(slices), 0.0, 1.0), 1.7 + 0.70 * close);
    open = mix(open, 1.0, smoothstep(0.6 * farthest, farthest, depth));
    finalColor = vec4(open, depth, shade, facing > 0.05 ? plane : -plane);
}
