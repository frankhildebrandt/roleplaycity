#version 330

#include "projection.glsl"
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
    vec2 toward;                // from here in pixels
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

Edge nearestEdge(ivec2 texel, vec3 center, vec3 normal, float reach) {
    vec2 toward = towardEdge(texel, center, normal, reach);
    float far = length(toward);
    // Right on a bend the picture gives no usable normal. The face has to go on in the other direction.
    float slack = 0.0025 + 0.0012 * -center.z;
    if (far == 0.0 || abs(dot(pointNear(texel, toward * (-2.0 / far)) - center, normal)) > slack)
        return Edge(vec2(0.0), center, false);
    // Follow the plane of the face to the edge, because the picture there already shows something else.
    vec3 ray = pointBehind(renderUV((vec2(texel) + 0.5 + toward) / vec2(textureSize(depthMap, 0))), 1.0);
    vec3 place = ray * (dot(center, normal) / dot(ray, normal));
    vec3 next = pointNear(texel, toward * (1.0 + 3.0 / far)) - place;
    // A pavement that only starts to slope has no edge.
    if (dot(next, normal) > -0.42 * length(next)) return Edge(vec2(0.0), center, false);
    return Edge(toward, place, length(next) > 2.5 * deepest);
}

vec3 inWorld(vec3 point) {
    return sideways * point.x + upwards * point.y + backwards * point.z;
}

// Noise at a place of the world. Edges along any axis cross it at an angle.
vec4 grainAt(vec3 place, float scale) {
    vec2 across = vec2(0.71, 0.53);
    vec2 near = place.xz + across * place.y, start = eye.xz + across * eye.y;
    return textureLod(noiseMap, near * scale + fract(start * scale), 0.0);
}

// Return in how many pixels to look for an edge. Chips are rare, so most places only need to find the worn line.
float searchFrom(vec3 place, float brittle, float metre) {
    float longest = grainAt(place, 0.31).a < 0.44 ? 0.016 * brittle + 1.5 / metre : deepest * brittle;
    return min(metre * longest, 48.0);
}

// How far the damage reaches into the face at this place of the edge, in metres: a worn line all along it with
// chips where something struck.
float damage(vec3 place, float brittle) {
    vec4 broad = grainAt(place, 0.31), fine = grainAt(place, 1.3);
    float struck = smoothstep(0.50, 0.60, broad.a) * smoothstep(0.38, 0.62, fine.r);
    return brittle * (0.002 + 0.012 * fine.a + (deepest - 0.014) * struck);
}

// A chip in an open edge shows what lies behind it. Otherwise it is a slanted face that gets half of its light from each
// side of the edge, paler than the weathered stone and dark where it cuts into the face.
vec3 broken(vec3 own, vec3 behind, bool open, float inside, vec3 place) {
    if (open) return behind;
    float pale = 0.98 + 0.34 * grainAt(place, 6.0).g;
    return mix(own, behind, 0.5) * pale * (1.0 - 0.38 * exp(-max(inside, 0.0) / 0.004));
}

void main() {
    ivec2 texel = ivec2(gl_FragCoord.xy);
    float cover = texelFetch(albedoMap, texel, 0).a, brittle = 2.0 * (1.0 - cover);
    if (cover < 0.45 || brittle < 0.05) discard;
    vec3 center = pointAt(texel);
    float depth = -center.z, pixel = depth / focal, largest = deepest * brittle / pixel;
    if (depth > farthest || largest < 1.0) discard;
    vec3 normal = normalAt(texel, center);
    Edge edge = nearestEdge(texel, center, normal, searchFrom(inWorld(center), brittle, 1.0 / pixel));
    if (edge.toward == vec2(0.0)) discard;

    float deep = damage(inWorld(edge.place), brittle), away = length(edge.place - center);
    // The outline of a round body is no edge.
    if (edge.open) deep *= smoothstep(0.10, 0.30, dot(normal, -normalize(center)));
    float cut = smoothstep(-0.7, 0.7, (deep - away) / pixel);
    vec3 own = texelFetch(scene, texel, 0).rgb;
    ivec2 mirrored = texel + ivec2(round(edge.toward * (2.0 + 1.0 / length(edge.toward))));
    vec3 behind = texelFetch(scene, clamp(mirrored, ivec2(0), textureSize(scene, 0) - 1), 0).rgb;
    float worn = edge.open ? 0.0 : 1.0 - smoothstep(0.0, 0.010 * brittle + pixel, away);
    vec3 rounded = mix(own, behind, 0.45 * worn) * (1.0 + 0.12 * brittle * worn);
    vec3 result = mix(rounded, broken(own, behind, edge.open, deep - away, inWorld(center)), cut);
    float share = (1.0 - smoothstep(0.6 * farthest, farthest, depth)) * smoothstep(1.0, 2.0, largest);
    finalColor = vec4(mix(own, result, share), 1.0);
}
