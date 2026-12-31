#version 330

#include "projection.glsl"
#include "tone.glsl"
#include "view_depth.glsl"
#include "view_points.glsl"
out vec4 finalColor;
uniform sampler2D scene;
uniform sampler2D albedoMap;    // alpha tells how brittle a surface is, see brittle.glsl
uniform sampler2D noiseMap;
// The axes of the camera and its place, so the damage stays where it is while the camera moves.
uniform vec3 sideways;
uniform vec3 upwards;
uniform vec3 backwards;
uniform vec3 eye;

const float farthest = 26.0;    // metres
const float deepest = 0.055;    // metres that a chip in the softest stone eats into a face
const int directions = 8, halvings = 6;

// The nearest place of an edge behind which the object turns away or ends.
struct Edge {
    ivec2 across;               // texel just beyond the edge, or the starting texel if none
    vec3 place;                 // seen from the eye
    bool open;                  // nothing of the object follows behind it
};

vec3 pointNear(ivec2 texel, vec2 step) {
    return pointAt(texel + ivec2(round(step)));
}

// Return how many pixels the face goes on in this direction, or a negative number when no edge is within reach.
float pixelsToEdge(ivec2 texel, vec3 center, vec3 normal, vec2 toward, float reach) {
    float slack = 0.0012 + 0.0006 * -center.z;
    vec3 step = pointNear(texel, toward * reach) - center;
    // Round columns bend away slowly and have no edge.
    if (dot(step, normal) > -max(slack, 0.22 * min(length(step), deepest))) return -1.0;
    float inside = 0.0, outside = reach;
    for (int i = 0; i < halvings && outside - inside > 0.6; ++i) {
        float middle = 0.5 * (inside + outside);
        if (dot(pointNear(texel, toward * middle) - center, normal) > -slack) inside = middle;
        else outside = middle;
    }
    return outside;
}

vec2 spoke(int i) {
    float angle = 6.2831853 * float(i) / float(directions);
    return vec2(cos(angle), sin(angle));
}

// Two neighbouring directions meet the same straight edge. The line through both places leads to the nearest one. Most
// surfaces have no edge around, so look there in every other direction only.
vec2 towardEdge(ivec2 texel, vec3 center, vec3 normal, float reach) {
    float hits[directions], nearest = reach;
    int best = -1;
    for (int i = 0; i < directions; ++i) {
        if (i == directions / 2 && best < 0) return vec2(0.0);
        int turn = i < directions / 2 ? 2 * i : 2 * i + 1 - directions;
        hits[turn] = pixelsToEdge(texel, center, normal, spoke(turn), reach);
        if (hits[turn] < 0.0 || hits[turn] >= nearest) continue;
        nearest = hits[turn];
        best = turn;
    }
    int before = (best + directions - 1) % directions, after = (best + 1) % directions;
    int other = hits[before] < 0.0 || (hits[after] >= 0.0 && hits[after] < hits[before]) ? after : before;
    vec2 a = spoke(best) * nearest;
    if (hits[other] < 0.0) return a;
    vec2 along = spoke(other) * hits[other] - a;
    float share = -dot(a, along) / max(dot(along, along), 0.01);
    return share < 0.0 || share > 1.0 ? a : a + share * along;
}

// Use the same neighbour to test the bend and to shade it. Looking further can cross a second edge.
Edge nearestEdge(ivec2 texel, vec3 center, vec3 normal, float reach) {
    Edge none = Edge(texel, center, false);
    vec2 toward = towardEdge(texel, center, normal, reach);
    float far = length(toward);
    // Right on a bend the picture gives no usable normal. The face has to go on in the other direction.
    float slack = 0.0025 + 0.0012 * -center.z;
    if (far == 0.0 || abs(dot(pointNear(texel, toward * (-2.0 / far)) - center, normal)) > slack)
        return none;
    // Follow the plane of the face to the edge, because the picture there already shows something else.
    ivec2 size = textureSize(depthMap, 0);
    vec3 ray = pointBehind(renderUV((vec2(texel) + 0.5 + toward) / vec2(size)), 1.0);
    float incidence = dot(ray, normal);
    if (incidence >= -0.04) return none;
    vec3 place = ray * (dot(center, normal) / incidence);
    ivec2 across = texel + ivec2(round(toward * (1.0 + 1.25 / far)));
    if (any(lessThan(across, ivec2(0))) || any(greaterThanEqual(across, size))) return none;
    vec3 next = pointAt(across) - place;
    float gap = length(next);
    if (dot(next, normal) >= -0.42 * gap) return none;
    bool open = gap > 2.5 * deepest;
    if (open && next.z >= 0.0) return none;
    return Edge(across, place, open);
}

vec3 inWorld(vec3 point) {
    return sideways * point.x + upwards * point.y + backwards * point.z;
}

// Different finishes can share a brittleness. Compare their unlit colours before borrowing light.
float continuity(vec4 material, Edge edge) {
    if (edge.open) return 1.0;
    vec4 other = texelFetch(albedoMap, edge.across, 0);
    if (abs(other.a - material.a) > 0.015) return 0.0;
    return 1.0 - smoothstep(0.20, 0.45, length(other.rgb - material.rgb));
}

// Filter the grain by the pixel footprint. Derivatives across a silhouette would include the background.
vec4 grainAt(vec3 place, float scale, float pixel) {
    vec2 across = vec2(0.71, 0.53);
    vec2 near = place.xz + across * place.y, start = eye.xz + across * eye.y;
    float width = scale * pixel;
    return textureGrad(noiseMap, near * scale + fract(start * scale), vec2(width, 0.0), vec2(0.0, width));
}

// Return in how many pixels to look for an edge. Chips are rare, so most places only need to find the worn line.
float searchFrom(vec3 place, float brittle, float pixel) {
    float struck = smoothstep(0.37, 0.47, grainAt(place, 0.31, pixel).a);
    float longest = mix(0.016 * brittle + 1.5 * pixel, deepest * brittle, struck);
    return min(longest / pixel, 48.0);
}

// Wear follows stretches of the edge. Small grains break out in groups at the impact sites.
float damage(vec3 place, float brittle, float pixel, out float rubbed) {
    vec4 broad = grainAt(place, 0.31, pixel), fine = grainAt(place, 1.3, pixel);
    rubbed = smoothstep(0.22, 0.72, 0.65 * broad.r + 0.35 * fine.a);
    float line = 0.002 + 0.012 * fine.a * mix(0.45, 1.0, rubbed);
    float struck = smoothstep(0.50, 0.60, broad.a) * smoothstep(0.38, 0.62, fine.r);
    float chip = deepest - 0.012 * smoothstep(0.25, 0.72, fine.b);
    return brittle * mix(line, chip, struck);
}

// The rough fracture scatters light from both faces across paler grains, with a dark root at the break.
vec3 broken(vec3 own, vec3 other, vec4 grain, float brittle, float inside) {
    vec3 facet = mix(own, other, 0.32 + 0.36 * grain.b);
    vec3 bare = mix(facet, vec3(luma(facet)), 0.22 * brittle);
    float pale = 1.0 + brittle * (0.04 + 0.25 * grain.g);
    float root = mix(0.68, 1.0, smoothstep(0.0, 0.007, inside));
    return bare * pale * root;
}

void main() {
    ivec2 texel = ivec2(gl_FragCoord.xy);
    vec4 material = texelFetch(albedoMap, texel, 0);
    float brittle = min(1.0, 2.0 * (1.0 - material.a));
    if (material.a < 0.45 || brittle < 0.05) discard;
    vec3 center = pointAt(texel);
    float depth = -center.z, pixel = depth / focal, largest = deepest * brittle / pixel;
    if (depth > farthest || largest < 1.0) discard;
    if (any(equal(texel, ivec2(0))) || any(equal(texel, textureSize(depthMap, 0) - 1))) discard;
    vec3 normal = normalAt(texel, center);
    Edge edge = nearestEdge(texel, center, normal, searchFrom(inWorld(center), brittle, pixel));
    if (edge.across == texel) discard;
    float rubbed, away = length(edge.place - center);
    if (away > deepest * brittle + pixel) discard;
    float match = continuity(material, edge);
    if (match == 0.0) discard;

    float facing = dot(normal, -normalize(center));
    float footprint = pixel / max(facing, 0.25);
    float deep = damage(inWorld(edge.place), brittle, footprint, rubbed);
    float exposed = mix(0.30, 1.0, smoothstep(-0.9, -0.15, inWorld(normal).y));
    deep *= exposed;
    if (edge.open) deep *= smoothstep(0.10, 0.30, facing);
    float cut = smoothstep(-0.7, 0.7, (deep - away) / pixel);
    float worn = exposed * rubbed * (1.0 - smoothstep(0.0, 0.012 * brittle + pixel, away));
    if (cut == 0.0 && (edge.open || worn == 0.0)) discard;
    vec3 own = texelFetch(scene, texel, 0).rgb;
    vec3 other = texelFetch(scene, edge.across, 0).rgb;
    vec3 result = mix(own, other, cut);
    if (!edge.open) {
        vec3 lip = mix(own, other, 0.45) + 0.18 * abs(own - other);
        vec3 rounded = mix(own, lip * (1.0 + 0.12 * brittle), worn);
        vec4 grain = grainAt(inWorld(center), 2.4, footprint);
        result = mix(rounded, broken(own, other, grain, brittle, deep - away), cut * smoothstep(0.004, 0.016, deep));
    }
    float share = (1.0 - smoothstep(0.6 * farthest, farthest, depth)) * smoothstep(1.0, 2.0, largest);
    finalColor = vec4(mix(own, result, share * match), 1.0);
}
