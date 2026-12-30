#version 330

#include "frame.glsl"
#include "projection.glsl"
#include "wind.glsl"
#include "lawn.glsl"
#include "skylight_grid.glsl"
uniform sampler2D lawnMap;  // height and cover of the ground, packed colour, length of the blades. The cover is negative
                            // where houses, roads or gardens may stand
uniform sampler2D coverMap; // what lies on top, seen from above
#include "stamp_map.glsl"
#include "trodden.glsl"
uniform vec4 block;         // corner of that map
#include "blossom.glsl"
uniform vec4 tiles[9];      // middle of the tile in each part of the map, one when it is filled
out vec3 offset;
out vec3 normal;
out vec4 tint;
out vec2 uv;                // along the blade and how close it stands
out vec2 secondary;
flat out float lodStep;
out vec3 rest;
flat out vec3 weathered;
out vec3 former;

// Dense blades around the feet, fewer and wider ones farther away. Each ring adds to the ones around it.
const float reaches[3] = float[3](6.0, 14.0, 32.0);

vec3 dice(ivec2 cell, int ring) {
    uvec3 v = uvec3(ivec3(cell, ring)) * 1664525u + 1013904223u;
    v.x += v.y * v.z; v.y += v.z * v.x; v.z += v.x * v.y;
    v ^= v >> 16u;
    v.x += v.y * v.z; v.y += v.z * v.x; v.z += v.x * v.y;
    return vec3(v & 0xffffu) / 65536.0;
}

// One vertex of the terrain. Without its tile there is no grass.
vec4 ground(ivec2 at) {
    ivec2 tile = ivec2(floor(vec2(at) / float(perTile)));
    ivec2 slot = tile - 3 * ivec2(floor(vec2(tile) / 3.0));
    vec4 filled = tiles[slot.y * 3 + slot.x];
    if (filled.w == 0.0 || filled.xy != vec2(tile * perTile) * spacing) return vec4(0.0);
    ivec2 side = ivec2(3 * perTile);
    return texelFetch(lawnMap, at - side * ivec2(floor(vec2(at) / vec2(side))), 0);
}

vec3 unpacked(float packed) {
    return floor(mod(packed / vec3(65536.0, 256.0, 1.0), 256.0)) / 255.0;
}

// Grass needs open ground above it. Below a crown nobody can look from above, so the plan of the island has to tell.
bool open(vec2 root, float free) {
    ivec2 size = textureSize(coverMap, 0);
    ivec2 at = ivec2(floor((root - block.xz) / span * vec2(size)));
    if (any(lessThan(at, ivec2(0))) || any(greaterThanEqual(at, size))) return false;
#ifndef RPC_GPU
    at.y = size.y - 1 - at.y;
#endif
    float top = texelFetch(coverMap, at, 0).g;
    return abs(top - openCover) < 0.0011 || top < 0.5 * (crownCover + 1.0) && free > 0.0;
}

// Blades lean away from legs. Below feet and wheels they lie flat along the slope.
vec3 yielding(vec3 grown, float along, float tall, vec4 tread, vec2 facing, vec2 rise) {
    vec2 aside = tread.xy + 0.15 * facing;
    vec2 level = aside * (0.95 * along * tall / max(length(aside), 0.01));
    vec3 lying = vec3(level.x, dot(rise, level) + 0.06 * along * tall, level.y);
    vec3 leaning = grown + vec3(tread.x, -0.25 * length(tread.xy), tread.y) * (0.8 * along * along * tall);
    return mix(leaning, lying, tread.w);
}

void main() {
    rest = weathered = vec3(0.0);
    int ring = gl_InstanceID / (perRing * perRing), i = gl_InstanceID % (perRing * perRing);
    float reach = reaches[ring], size = 2.0 * reach / float(perRing);
    ivec2 cell = ivec2(floor(eye.xz / size)) + ivec2(i % perRing, i / perRing) - perRing / 2;
    vec3 chance = dice(cell, ring), look = dice(cell, ring + 7);
    vec2 root = (vec2(cell) + chance.xy) * size;
    float away = length(root - eye.xz), grown = 1.0 - smoothstep(0.55, 1.0, away / reach);

    // The same triangles as the mesh of the terrain, so no blade floats or sinks.
    vec2 q = (root + 24.0) / spacing, f = fract(q);
    ivec2 at = ivec2(floor(q));
    int turn = f.x + f.y > 1.0 ? -1 : 1;
    if (turn < 0) { at += 1; f = 1.0 - f; }
    vec4 a = ground(at), b = ground(at + ivec2(turn, 0)), c = ground(at + ivec2(0, turn));
    vec3 share = vec3(1.0 - f.x - f.y, f);
    // Half the way to bare ground is bare as well. That keeps every blade off the edge of a road.
    float cover = 2.0 * dot(share, abs(vec3(a.y, b.y, c.y))) - 1.0, free = 2.0 * dot(share, step(0.0001, vec3(a.y, b.y, c.y))) - 1.0;
    vec3 middle = vec3(root.x, dot(share, vec3(a.x, b.x, c.x)), root.y) - origin;
    vec4 spot = viewProjection * vec4(middle, 1.0);
    bool seen = spot.w > -0.5 && abs(spot.x) < spot.w * 1.1 + 1.0;
    if (chance.z >= cover || grown <= 0.0 || !seen || !open(root, free)) {
        offset = normal = former = vec3(0.0);
        tint = vec4(0.0);
        uv = secondary = vec2(0.0);
        lodStep = 0.0;
        gl_Position = vec4(2.0, 2.0, 2.0, 1.0);
        gl_ClipDistance[0] = 1.0;
        return;
    }

    float along = gl_VertexID == 4 ? 1.0 : 0.5 * float(gl_VertexID / 2);
    float side = gl_VertexID == 4 ? 0.0 : float(gl_VertexID % 2) - 0.5;
    bool blooming = blooms(root, look, dot(share, vec3(a.w, b.w, c.w)));
    if (blooming) { along = 1.0; side = 0.0; }
    float angle = 6.2831853 * look.x, tall = dot(share, vec3(a.w, b.w, c.w)) * (0.55 + 0.75 * look.y) * grown;
    tall *= 1.0 - 0.75 * snow;
    vec2 facing = vec2(cos(angle), sin(angle));
    // Never let a blade get thinner than about a pixel, or it would flicker.
    float width = (0.009 + 0.0016 * away) * (1.0 - 0.55 * along) * (0.8 + 0.5 * look.z);
    vec2 across = normalize(mix(vec2(-facing.y, facing.x), vec2(root.y - eye.z, eye.x - root.x) / max(away, 0.01), 0.6) + 0.0001);
    vec2 lean = facing * (0.10 + 0.38 * look.z);
    float ripple = 0.09 * sin(3.3 * time + 6.28 * look.y), earlier = 0.09 * sin(3.3 * previousTime + 6.28 * look.y);
    vec2 bend = lean + (downwind + ripple) * 0.95 * breeze() * gust(gustPhase(root, time), time);
    vec2 bent = lean + (downwind + earlier) * 0.95 * breeze() * gust(gustPhase(root, previousTime), previousTime);
    float curve = along * along * tall;
    vec3 blade = middle + vec3(across.x, 0.0, across.y) * side * width;
    vec3 stem = vec3(bend.x * curve, tall * along - 0.35 * dot(bend, bend) * curve - 0.02, bend.y * curve);
    vec3 stood = vec3(bent.x * curve, tall * along - 0.35 * dot(bent, bent) * curve - 0.02, bent.y * curve);
    vec4 tread = treadAt(trodden[0], root);
    vec2 rise = float(turn) * vec2(b.x - a.x, c.x - a.x) / spacing;
    offset = blade + yielding(stem, along, tall, tread, facing, rise);
    former = blade + yielding(stood, along, tall, treadAt(trodden[1], root), facing, rise);

    // Light a blade almost like the ground below it. Otherwise the meadow would change its brightness where it ends.
    vec3 slope = float(turn) * vec3(a.x - b.x, 0.0, a.x - c.x);
    normal = normalize(vec3(slope.x, spacing, slope.z) / spacing + 0.35 * vec3(facing.x, 0.0, facing.y) * grown);
    tint = vec4(unpacked(a.z) * share.x + unpacked(b.z) * share.y + unpacked(c.z) * share.z, 1.0);
    tint.rgb *= mix(vec3(1.0), mix(vec3(0.86, 0.94, 0.90), vec3(1.16, 1.07, 0.92), look.x), grown);
    uv = vec2(along * (1.0 - tread.w), grown);
    secondary = vec2(0.0);
    lodStep = 0.0;
    if (blooming) {
        uv = headCorner(gl_VertexID);
        vec3 petal = blossom(uv, eye - origin - offset, away, look.y) * grown;
        offset += petal;
        former += petal;
        tint.rgb = petals(root, look);
        secondary.y = 1.0;
    }
    gl_Position = viewProjection * vec4(offset, 1.0);
    gl_ClipDistance[0] = 1.0;
}
