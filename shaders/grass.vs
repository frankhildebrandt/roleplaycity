#version 330

#include "frame.glsl"
#include "projection.glsl"
#include "wind.glsl"
#include "lawn.glsl"
#include "skylight_grid.glsl"
#include "cell_dice.glsl"
uniform sampler2D lawnMap;  // height and cover of the ground, packed colour, length of the blades. The cover is negative
                            // where houses, roads or gardens may stand
uniform sampler2D coverMap; // what lies on top, seen from above
#include "stamp_map.glsl"
#include "trodden.glsl"
uniform vec4 block;         // corner of that map, blades in each patch
uniform vec4 spread;        // see native/graphics/lawn_patches.hpp
#include "blossom.glsl"
uniform vec4 tiles[25];     // middle of the tile in each part of the map, one when it is filled
uniform vec4 patches[200];  // column and row
out vec3 offset;
out vec3 normal;
out vec4 tint;
out vec2 uv;                // along the blade and how close it stands
out vec2 secondary;
flat out float lodStep;
out vec3 rest;
flat out vec3 weathered;
out vec3 former;

const float patchSize = 4.0;

// The corners of both shapes: across the blade in widths, along it, then across it in lengths. Blades that stand far away
// are two that share a root.
const vec3 stalk[5] = vec3[5](vec3(-0.5, 0.0, 0.0), vec3(0.5, 0.0, 0.0), vec3(-0.5, 0.5, 0.0), vec3(0.5, 0.5, 0.0), vec3(0.0, 1.0, 0.0));
const vec3 fork[5] = vec3[5](vec3(0.0, 1.0, -0.38), vec3(-0.5, 0.0, 0.0), vec3(0.0, 0.3, 0.0), vec3(0.5, 0.0, 0.0), vec3(0.0, 0.85, 0.38));

// The distance up to which a blade stands. The later ones of a patch give way first, so the meadow thins out evenly
// without any border. Keep it in step with stepAt() in native/graphics/lawn_patches.cpp.
float ownReach(int number) {
    float before = float(number) / (patchSize * patchSize);
    return spread.y * pow(1.0 + before / spread.z, -1.0 / spread.w);
}

// Spread the blades so that the first ones of any number cover the patch evenly.
vec2 scattered(int number, vec2 chance) {
    vec2 even = float(number) * vec2(0.7548776662, 0.5698402910);
    return fract(even + 0.4 * (chance - 0.5) / sqrt(float(number) + 1.0));
}

// One vertex of the terrain. Without its tile there is no grass.
vec4 ground(ivec2 at) {
    ivec2 tile = ivec2(floor(vec2(at) / float(perTile)));
    ivec2 slot = tile - tilesAcross * ivec2(floor(vec2(tile) / float(tilesAcross)));
    vec4 filled = tiles[slot.y * tilesAcross + slot.x];
    if (filled.w == 0.0 || filled.xy != vec2(tile * perTile) * spacing) return vec4(0.0);
    ivec2 side = ivec2(tilesAcross * perTile);
    return texelFetch(lawnMap, at - side * ivec2(floor(vec2(at) / vec2(side))), 0);
}

vec3 unpacked(float packed) {
    return floor(mod(packed / vec3(65536.0, 256.0, 1.0), 256.0)) / 255.0;
}

// Grass needs open ground above it. Below a crown nobody can look from above, so the plan of the island has to tell.
// It also decides alone beyond the map from above.
bool open(vec2 root, float free) {
    ivec2 size = textureSize(coverMap, 0);
    ivec2 at = ivec2(floor((root - block.xz) / span * vec2(size)));
    if (any(lessThan(at, ivec2(0))) || any(greaterThanEqual(at, size))) return free > 0.0;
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
    vec3 lying = vec3(level.x, dot(rise, level) + 0.03 * along * tall, level.y);
    vec3 leaning = grown + vec3(tread.x, -0.25 * length(tread.xy), tread.y) * (0.8 * along * along * tall);
    return mix(leaning, lying, tread.w);
}

void main() {
    offset = normal = former = rest = weathered = vec3(0.0);
    tint = vec4(0.0);
    uv = secondary = vec2(0.0);
    lodStep = 0.0;
    gl_Position = vec4(2.0, 2.0, 2.0, 1.0);
    gl_ClipDistance[0] = 1.0;
    int blades = int(block.w), number = gl_InstanceID % blades;
    ivec2 cell = ivec2(patches[gl_InstanceID / blades].xy);
    vec3 chance = dice(cell, 2 * number), look = dice(cell, 2 * number + 1);
    vec2 root = (vec2(cell) + scattered(number, chance.xy)) * patchSize;
    float reach = ownReach(number), away = length(root - eye.xz), grown = 1.0 - smoothstep(0.7, 1.0, away / reach);
    if (grown <= 0.0) return;

    // The same triangles as the mesh of the terrain, so no blade floats or sinks.
    vec2 q = (root + 24.0) / spacing, f = fract(q);
    ivec2 at = ivec2(floor(q));
    int turn = f.x + f.y > 1.0 ? -1 : 1;
    if (turn < 0) { at += 1; f = 1.0 - f; }
    vec4 a = ground(at), b = ground(at + ivec2(turn, 0)), c = ground(at + ivec2(0, turn));
    vec3 share = vec3(1.0 - f.x - f.y, f);
    // Half the way to bare ground is bare as well. That keeps every blade off the edge of a road.
    float cover = 2.0 * dot(share, abs(vec3(a.y, b.y, c.y))) - 1.0, free = 2.0 * dot(share, step(0.0001, vec3(a.y, b.y, c.y))) - 1.0;
    // Where the plan leaves it to the map from above, the grass ends before that map does.
    if (free <= 0.0) grown *= 1.0 - smoothstep(40.0, 54.0, away);
    vec3 middle = vec3(root.x, dot(share, vec3(a.x, b.x, c.x)), root.y) - origin;
    if (chance.z >= cover || grown <= 0.0 || !open(root, free)) return;

    bool tuft = reach > 20.0;
    vec3 corner = tuft ? fork[gl_VertexID] : stalk[gl_VertexID];
    bool blooming = blooms(root, look, dot(share, vec3(a.w, b.w, c.w)));
    if (blooming) { corner = vec3(0.0, 1.0, 0.0); tuft = false; }
    float along = corner.y;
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
    if (tuft) width *= 2.0;
    vec3 blade = middle + vec3(across.x, 0.0, across.y) * (corner.x * width + corner.z * tall);
    vec3 stem = vec3(bend.x * curve, tall * along - 0.35 * dot(bend, bend) * curve - 0.02, bend.y * curve);
    vec3 stood = vec3(bent.x * curve, tall * along - 0.35 * dot(bent, bent) * curve - 0.02, bent.y * curve);
    vec4 tread = treadAt(trodden[0], root);
    vec2 rise = float(turn) * vec2(b.x - a.x, c.x - a.x) / spacing;
    offset = blade + yielding(stem, along, tall, tread, facing, rise);
    former = blade + yielding(stood, along, tall, treadAt(trodden[1], root), facing, rise);

    // Light a blade almost like the ground below it. Otherwise the meadow would change its brightness where it ends.
    // Far away the blades share one tone, because single ones would flicker there.
    float distinct = grown * (1.0 - 0.9 * smoothstep(5.0, 28.0, away));
    vec3 slope = float(turn) * vec3(a.x - b.x, 0.0, a.x - c.x);
    normal = normalize(vec3(slope.x, spacing, slope.z) / spacing + 0.35 * vec3(facing.x, 0.0, facing.y) * distinct);
    tint = vec4(unpacked(a.z) * share.x + unpacked(b.z) * share.y + unpacked(c.z) * share.z, 1.0);
    tint.rgb *= mix(vec3(1.0), mix(vec3(0.86, 0.94, 0.90), vec3(1.16, 1.07, 0.92), look.x), distinct);
    uv = vec2(along * (1.0 - tread.w), distinct);
    if (blooming) {
        uv = headCorner(gl_VertexID);
        vec3 petal = blossom(uv, eye - origin - offset, away, look.y) * grown;
        offset += petal;
        former += petal;
        tint.rgb = petals(root, look);
        secondary.y = 1.0;
    }
    gl_Position = viewProjection * vec4(offset, 1.0);
}
