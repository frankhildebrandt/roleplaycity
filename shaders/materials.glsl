uniform sampler2DArray materialMap;     // colour, height
uniform sampler2DArray reliefMap;       // slope, roughness, light that reaches the hollows

// From one pixel to the next in metres, set at the start of main(). Neighbours may show another material,
// so the usual derivatives of texture coordinates would be wrong along every border.
vec3 stepX, stepY;

#include "grain.glsl"
#include "tile.glsl"

// Two directions on a surface for its pattern: level along a wall and up its height or up the slope of a roof.
struct Face {
    vec3 side, up;
};
const Face level = Face(vec3(1.0, 0.0, 0.0), vec3(0.0, 0.0, 1.0));

vec2 pattern(Face face, float scale) {
    return vec2(tiled(face.side * scale, origin, offset), tiled(face.up * scale, origin, offset));
}

vec2 ground(float scale) {
    return pattern(level, scale);
}

// A pattern would twist on a bent surface, so there it follows the nearest axes of the world.
Face faceOf(vec3 n, bool bent) {
    vec3 a = abs(n);
    if (a.y > 0.999 || (bent && a.y > max(a.x, a.z))) return level;
    if (bent) return Face(a.x > a.z * 1.01 ? vec3(0.0, 0.0, 1.0) : vec3(1.0, 0.0, 0.0), vec3(0.0, 1.0, 0.0));
    n = normalize(round(n * 512.0));
    vec3 side = normalize(vec3(n.z, 0.0, -n.x));
    return Face(side, cross(n, side));
}

vec2 along(Face face, vec3 p) {
    return vec2(dot(p, face.side), dot(p, face.up));
}

vec4 noiseOn(Face face, float scale) {
    vec2 uv = pattern(face, scale);
    return textureGrad(noiseMap, uv, scale * along(face, stepX), scale * along(face, stepY));
}

vec3 tilt(vec3 n, Face face, vec2 slope) {
    return normalize(n + face.side * slope.x + face.up * slope.y);
}

// One place on a generated material. The tone multiplies a painted colour in display values.
struct Grain {
    vec3 tone;
    vec2 slope;
    float height, gloss, open;
};

// Blades and leaves shimmer in motion when they are filtered as sharply as a photo would be.
const float calm = 1.4;

// Follow the view into the hollows of a material and return how far the visible place lies from the one on the surface,
// in tiles. The highest stones touch the surface. Skip projections too oblique to follow the actual triangle.
vec2 sunk(int layer, Face face, vec3 at, vec2 dx, vec2 dy) {
    float deep = relief * depthOf[layer] * (1.0 - smoothstep(6.0, 12.0, length(offset)));
    if (deep <= 0.0) return vec2(0.0);
    vec3 area = cross(stepX, stepY), front = cross(face.side, face.up);
    deep *= smoothstep(0.80, 0.95, abs(dot(front, area)) / max(length(area), 1e-12));
    if (deep <= 0.0) return vec2(0.0);
    vec3 view = normalize(offset);
    float facing = max(abs(dot(view, front)), 0.12);
    vec2 reach = along(face, view) * deep / facing * tilesPerMetre[layer];
    float mip = 0.5 * log2(max(length(dx) * length(dy), 1e-12)) + log2(float(textureSize(materialMap, 0).x));
    float stride = 1.0 / mix(26.0, 9.0, facing), depth = 0.0, above = 1.0 - textureLod(materialMap, at, mip).a, last = above;
    while (depth < 1.0 && above > 0.0) {
        depth += stride;
        last = above;
        above = 1.0 - depth - textureLod(materialMap, at + vec3(reach * depth, 0.0), mip).a;
    }
    return reach * (depth - stride * above / min(above - last, -0.0001));
}

// Everything the light has to know about a surface besides its colour.
struct Finish {
    vec3 normal;
    float gloss, open;
};

struct GroundSample {
    vec3 tone;
    float height;
    Finish finish;
};

// The tone averages one, so paint decides the colour and a far wall looks just like a near one.
vec3 materialMean(int layer) {
    return max(textureLod(materialMap, vec3(0.5, 0.5, layer), 16.0).rgb, 0.01);
}

Grain readGrain(vec4 texel, vec4 shape, vec3 mean) {
    return Grain(sqrt(texel.rgb / mean), shape.xy * 2.0 - 1.004, texel.a, 1.0 - shape.z, shape.w);
}

// Only road surfaces set this after the shelter lookup. Asphalt on other meshes stays dry.
float reliefWater = 0.0;

// Wet highlights can jump between the steep sides of a single asphalt grain.
// Add up to one grit cell in quadrature, limiting the spread to keep the relief in close-ups.
Grain singleTile(int layer, Face face, vec2 shift) {
    float scale = tilesPerMetre[layer];
    vec3 at = vec3(pattern(face, scale) + shift, layer);
    vec2 dx = calm * scale * along(face, stepX), dy = calm * scale * along(face, stepY);
    at.xy += sunk(layer, face, at, dx, dy);
    vec4 texel = textureGrad(materialMap, at, dx, dy);
    if (layer == ASPHALT && reliefWater > 0.0) {
        float grit = reliefWater / 230.0;
        float spread = min(1.5, sqrt(1.0 + grit * grit / max(dot(dx, dx) + dot(dy, dy), 1e-12)));
        dx *= spread;
        dy *= spread;
    }
    return readGrain(texel, textureGrad(reliefMap, at, dx, dy), materialMean(layer));
}

#include "minerals.glsl"

Grain material(int layer, Face face, vec2 shift) {
    if (mineral(layer)) return mineralPlane(layer, face, tilesFor(layer, shift), 1.0);
    return singleTile(layer, face, shift);
}

void apply(Grain grain, Face face, inout vec3 color, inout Finish finish) {
    color *= grain.tone;
    finish = Finish(tilt(finish.normal, face, grain.slope), grain.gloss, grain.open);
}

// Pass level and the unperturbed unit normal of the terrain. The result carries a colour multiplier,
// the blended height and a ready-to-light finish with a world-space normal, even on vertical rock.
GroundSample groundMaterial(int layer, Face base, vec3 n) {
    if (mineral(layer)) return triplanar(layer, base, n);
    Grain g = singleTile(layer, base, vec2(0.0));
    return GroundSample(g.tone, g.height, Finish(tilt(n, base, g.slope), g.gloss, g.open));
}

// Plane trees shed their bark in flakes, which leaves cream, olive and brown patches on a smooth stem. Only their paint is
// a cold grey, see games/linden/scenery/nature/wood.lua.
vec3 flaked(vec3 paint, Face face, inout Grain grain) {
    if (paint.r - paint.b > 0.035) return paint;
    vec4 flakes = noiseOn(face, 0.62);
    vec3 patches = mix(vec3(1.18, 1.22, 1.02), vec3(0.92, 0.95, 0.73), smoothstep(0.46, 0.50, flakes.r));
    grain.tone = mix(grain.tone, vec3(1.0), 0.6);
    return paint * mix(patches, vec3(0.76, 0.73, 0.60), smoothstep(0.56, 0.60, flakes.g));
}

// Geometry painted with the tag of a material. Broad stains hide the repeats of the tile.
void coat(int layer, bool bent, inout vec3 color, inout Finish finish) {
    if (mineral(layer)) {
        GroundSample surface = groundMaterial(layer, level, finish.normal);
        color *= surface.tone * (1.0 + 0.24 * (noiseOn(outcrop, 0.053).r - 0.5));
        finish = surface.finish;
        return;
    }
    Face face = faceOf(finish.normal, bent);
    Grain grain = singleTile(layer, face, vec2(0.0));
    if (layer == BARK) color = flaked(color, face, grain);
    apply(grain, face, color, finish);
    color *= 1.0 + 0.24 * (noiseOn(face, 0.053).r - 0.5);
}

// The generated relief already encodes gaps between leaves. Farther away they would alias, so the corners of the triangles
// give way to larger clumps, which also break up the flat light on each of them.
void canopy(int layer, float distanceToEye, vec3 view, inout vec3 color, inout Finish finish) {
    // Project on the actual triangle, independently of the rounded crown lighting.
    Face face = faceOf(normalize(cross(stepX, stepY)), true);
    Grain leaves = singleTile(layer, face, vec2(0.0));
    vec4 group = noiseOn(face, 0.71);
    float rim = 1.0 - abs(dot(finish.normal, view));
    vec3 bary = vec3(uv, 1.0 - uv.x - uv.y);
    float corner = smoothstep(0.35, 0.88, dot(bary, bary));
    float opening = layer == LEAVES ? 0.37 + 0.19 * rim + 0.75 * corner : 0.115 + 0.064 * rim + 0.40 * corner;
    opening += (layer == LEAVES ? 0.35 : 0.22) * (group.r - 0.5);
    float fade = 1.0 - smoothstep(24.0, 89.0, distanceToEye);
    float clumps = (1.0 - fade) * (1.0 - smoothstep(120.0, 240.0, distanceToEye));
    if (leaves.height < opening * fade || 0.9 * corner + 1.3 * (group.r - 0.5) > 1.0 - 0.45 * clumps) discard;
    apply(leaves, face, color, finish);
    finish.normal = normalize(finish.normal + 0.8 * clumps * (group.rga - 0.5));
    color *= 0.91 + 0.25 * group.g;
}

// A tree carries loose sprays of leaves. Every triangle is one of them and its first corner points to the wood. It frays
// into a round clump with holes that let the sky through, and the light fades towards the wood.
void crown(int layer, float distanceToEye, inout vec3 color, inout Finish finish) {
    Face face = faceOf(normalize(cross(stepX, stepY)), true);
    Grain leaves = singleTile(layer, face, vec2(0.0));
    vec4 clumps = noiseOn(face, layer == LEAVES ? 0.34 : 0.62) - 0.5;
    float mean = textureLod(materialMap, vec3(0.5, 0.5, layer), 16.0).a;
    float inside = 1.0 - uv.x - uv.y;
    float middle = smoothstep(0.0, 0.7, 27.0 * inside * uv.x * uv.y);
    float away = smoothstep(24.0, 89.0, distanceToEye);
    float leafy = mix(0.9, 0.4, away) * (leaves.height - mean);
    if (0.9 * middle + 3.2 * clumps.r + 2.2 * clumps.a + leafy < 0.46 - 0.16 * away) discard;
    apply(leaves, face, color, finish);
    finish.normal = normalize(finish.normal + 2.0 * clumps.rga);
    finish.open *= 1.0 - 0.5 * inside;
    color *= (1.06 + 0.9 * clumps.r + 0.9 * clumps.a) * (1.10 - 0.40 * inside);
}

// Plain paint on wood, metal and trim is never quite even.
void paint(bool bent, float near, inout vec3 color, inout Finish finish) {
    Face face = faceOf(finish.normal, bent);
    vec4 broad = noiseOn(face, 0.061), fine = noiseOn(face, 0.53);
    color *= 1.0 + 0.10 * (broad.r - 0.5) + near * (0.07 * (fine.a - 0.5) + 0.05 * (fine.g - 0.5));
    finish.gloss = 0.24;
}

// Car paint lies under a smooth clear coat, and its metal flakes strengthen what it mirrors.
void lacquer(bool bent, float near, inout vec3 color, inout Finish finish, inout float metal) {
    paint(bent, near, color, finish);
    if (polish == 0.0) return;
    finish.gloss = 0.90;
    metal = 0.22;
}
