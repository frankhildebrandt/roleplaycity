#version 330

// Rain that runs off roofs, canopies and awnings. Every texel of the map from above is an instance. Where one stands
// high over its neighbour, drops let go of the edge, splash and keep the ground below damp. Places, moments and amounts
// follow from the clock, the map and the weather there, so everyone sees the same drops.
#include "frame.glsl"
#include "lawn.glsl"
#include "skylight_grid.glsl"
#include "frost.glsl"
#include "pouring.glsl"
#include "streak.glsl"
#include "cell_dice.glsl"
uniform sampler2D coverMap; // height and kind of what lies on top, see cover.fs
uniform vec4 block;         // corner of that map, texels along each side of the square before the camera
out vec3 offset;
out vec3 normal;
out vec4 tint;              // as in drops.glsl
out vec2 uv;
out vec2 secondary;
flat out float lodStep;
out vec3 rest;
flat out vec3 weathered;
out vec3 former;

// The triangles of an instance: drops, then a ring on the ground and the damp patch.
const int DROPS = 6, RING = DROPS, PATCH = DROPS + 1;
const float overhang = 1.1; // metres that a roof stands above the ground or a counter at least
const float hop = 0.24;     // seconds that a splash is in the air
const ivec2 ways[4] = ivec2[4](ivec2(1, 0), ivec2(-1, 0), ivec2(0, 1), ivec2(0, -1));

struct Eave {
    vec3 edge;              // on the border between the texels, relative to origin
    ivec2 way;              // away from the roof
    float fall, flow, below;
};

vec2 above(ivec2 at) { return texelFetch(coverMap, at, 0).rg; }
bool leafy(float kind) { return kind < 0.5 * (crownCover + 1.0); }
bool grassy(float kind) { return abs(kind - openCover) < 0.0011; }
bool watery(float kind) { return abs(kind - waterCover) < 0.0011; }

// Most texels lie beside the view. Leave them out before anything looks at the map. Heights only change the depth.
bool seen(vec2 place) {
    vec4 low = viewProjection * vec4(place.x - origin.x, eye.y - origin.y - 10.0, place.y - origin.z, 1.0);
    vec4 high = low + 40.0 * viewProjection[1];
    float depth = max(low.w, high.w);
    return depth > 0.0 && min(abs(low.x), abs(high.x)) < depth + 2.0;
}

// Whether a roof goes on for three texels in a row beside its edge. Garden walls and beams are narrower.
bool broad(ivec2 at, ivec2 side, float top) {
    bool left = above(at - side).x > top - 0.6, right = above(at + side).x > top - 0.6;
    return left && right || left && above(at - 2 * side).x > top - 0.6 || right && above(at + 2 * side).x > top - 0.6;
}

// A roof is wider than a wall or a post. Steep ones lead their water to the eaves, flat canopies drip all around and the
// flat roofs of tall houses have drains of their own.
bool find(ivec2 at, float texel, out Eave eave) {
    vec2 roof = above(at), ground = vec2(1000.0, 0.0);
    if (leafy(roof.y) || grassy(roof.y)) return false;
    for (int i = 0; i < 4; ++i) {
        vec2 next = above(at + ways[i]);
        if (next.x < ground.x) {
            ground = next;
            eave.way = ways[i];
        }
    }
    eave.fall = roof.x - ground.x;
    eave.below = ground.y;
    if (eave.fall < overhang || eave.fall > 100.0 || watery(ground.y)) return false;
    float near = above(at - eave.way).x - roof.x, far = above(at - 2 * eave.way).x - roof.x;
    if (min(near, far) < -0.5 || !broad(at, eave.way.yx, roof.x)) return false;
    float slope = 0.5 * far / texel, low = 1.0 - smoothstep(4.0, 6.5, eave.fall);
    eave.flow = max(smoothstep(0.03, 0.20, slope), 0.7 * low * smoothstep(-0.3, -0.05, slope));
    vec2 edge = (vec2(at) + 0.5 + 0.5 * vec2(eave.way)) * texel;
    eave.edge = block.xyz + vec3(edge.x, roof.x, edge.y) - origin;
    return eave.flow > 0.0;
}

// Return the cover of the drop and move the point to its corner. It falls, bounces once and lets the next one form.
float drip(Eave eave, ivec2 cell, int number, vec2 corner, float texel, inout vec3 point) {
    vec3 habit = dice(cell, number);
    float flight = sqrt(2.0 * eave.fall / GRAVITY);
    float cycle = (flight + hop) * (1.0 + 0.8 * habit.x), turn = time / cycle + habit.y;
    float age = fract(turn) * cycle;
    vec3 luck = dice(cell, number + DROPS * (1 + int(mod(floor(turn), 4096.0))));
    if (luck.x >= eave.flow * dripping() * (0.4 + 1.2 * habit.z) || age >= flight + hop) return 0.0;
    vec2 outward = vec2(eave.way), side = outward.yx;
    point.xz += side * (luck.y - 0.5) * texel + outward * (0.06 + 0.07 * luck.z);
    float size = 0.006 + 0.004 * habit.z, seconds = min(age, flight);
    vec3 speed = vec3(0.0, -GRAVITY * seconds, 0.0);
    point.y -= 0.5 * GRAVITY * seconds * seconds;
    if (age > flight) {
        seconds = age - flight;
        float turned = 6.2832 * luck.y;
        speed = vec3(0.6 * cos(turned), 0.5 * GRAVITY * hop, 0.6 * sin(turned));
        point += speed * seconds;
        point.y -= 0.5 * GRAVITY * seconds * seconds;
        speed.y -= GRAVITY * seconds;
        size *= 0.6;
    }
    return 0.9 * streak(corner, speed, size, point) * smoothstep(0.0, 0.05, age);
}

// Rings spread on wet ground at places and moments of their own.
float ring(Eave eave, ivec2 cell, vec2 corner, float texel, inout vec3 point) {
    vec3 habit = dice(cell, RING);
    float life = 0.45 + 0.3 * habit.x, turn = time / life + habit.y, age = fract(turn);
    vec3 luck = dice(cell, RING + DROPS * (4097 + int(mod(floor(turn), 4096.0))));
    if (luck.x >= 0.9 * eave.flow * dripping()) return 0.0;
    vec2 outward = vec2(eave.way);
    point.xz += outward.yx * (luck.y - 0.5) * texel + outward * (0.02 + 0.12 * luck.z);
    point += flatDisc(corner, 0.02 + 0.11 * age, uv);
    return 0.9 * (1.0 - age) * (1.0 - age);
}

// The ground around dries evenly. Here it stays wet for longer, so this patch covers the difference after the rain. They
// overlap enough to do with every other texel.
float damp(Eave eave, ivec2 cell, vec2 corner, inout vec3 point) {
    if (((cell.x + cell.y) & 1) == 1) return 0.0;
    float extra = smoothstep(0.0, 0.25, weather.w) - weather.w;
    point += flatDisc(corner, 0.45, uv);
    return 0.85 * eave.flow * (1.0 - cold()) * extra;
}

void main() {
    int triangle = gl_VertexID / 3, across = int(block.w);
    vec2 corner = vec2(gl_VertexID % 3 == 2 ? 0 : 2 * (gl_VertexID % 3) - 1, gl_VertexID % 3 == 2);
    offset = normal = former = rest = weathered = vec3(0.0);
    tint = vec4(0.0);
    uv = corner;
    lodStep = 0.0;
    gl_Position = vec4(2.0, 2.0, 2.0, 1.0);
    gl_ClipDistance[0] = 1.0;

    ivec2 size = textureSize(coverMap, 0);
    float texel = span / float(size.x);
    float side = float(across) * texel, reach = 0.62 * side;
    vec2 ahead = vec2(viewProjection[0].w, viewProjection[2].w);
    ivec2 at = ivec2(floor((eye.xz + 0.3 * side * ahead - block.xz) / texel)) - across / 2 + ivec2(gl_InstanceID % across, gl_InstanceID / across);
    ivec2 cell = at + ivec2(round(block.xz / texel));
    secondary = vec2(dice(cell, triangle).x, triangle == PATCH ? -60.0 : -1.0);
    if (any(lessThan(at, ivec2(2))) || any(greaterThanEqual(at, size - 2))) return;
    vec2 place = block.xz + (vec2(at) + 0.5) * texel;
    float away = length(place - eye.xz);
    Eave eave;
    if (away > reach || !seen(place) || !find(at, texel, eave)) return;
    visitWeather(eave.edge.xz + origin.xz);
    if (weather.y + weather.w <= 0.0) return;

    vec3 point = eave.edge;
    float cover = 1.0 - smoothstep(0.75, 1.0, away / reach);
    if (triangle < DROPS) {
        cover *= drip(eave, cell, triangle, corner, texel, point);
    } else {
        if (grassy(eave.below) || leafy(eave.below)) return;
        point.y += 0.012 - eave.fall;
        cover *= triangle == RING ? ring(eave, cell, corner, texel, point) : damp(eave, cell, corner, point);
    }
    if (cover <= 0.004) return;
    offset = former = point;
    normal = vec3(0.0, 1.0, 0.0);
    tint = vec4(0.0, 0.0, triangle < DROPS ? 0.0 : 1.0, cover);
    gl_Position = viewProjection * vec4(point, 1.0);
}
