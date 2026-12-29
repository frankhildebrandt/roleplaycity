uniform sampler2DArray materialMap;     // colour, height
uniform sampler2DArray reliefMap;       // slope, roughness, light that reaches the hollows

// From one pixel to the next in metres, set at the start of main(). Neighbours may show another material,
// so the usual derivatives of texture coordinates would be wrong along every border.
vec3 stepX, stepY;

// One stable random number per cell, for slabs, panes and stars.
float grain(vec2 p) {
    vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
    q += dot(q, q.yzx + 33.33);
    return fract((q.x + q.y) * q.z);
}

// World coordinates for a texture that repeats. Miles from the centre of the world their plain sum is too
// coarse for fine patterns, which would crawl with every step. Leave out the whole repeats of the origin.
vec2 tiled(vec2 near, vec2 start, float scale) {
    return near * scale + fract(start * scale);
}

vec2 ground(float scale) {
    return tiled(offset.xz, origin.xz, scale);
}

// Two directions on a surface for its pattern: level along a wall and up its height or up the slope of a roof.
struct Face {
    vec3 side, up;
};
const Face level = Face(vec3(1.0, 0.0, 0.0), vec3(0.0, 0.0, 1.0));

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
    vec2 uv = tiled(along(face, offset), along(face, origin), scale);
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
// in tiles. The highest stones touch the surface, so feet and wheels stand on them. Bent surfaces stay flat, because
// their pattern is projected from the side.
vec2 sunk(int layer, Face face, vec3 at, vec2 dx, vec2 dy) {
    float deep = relief * depthOf[layer] * (1.0 - smoothstep(6.0, 12.0, length(offset)));
    if (deep <= 0.0) return vec2(0.0);
    vec3 view = normalize(offset), front = cross(face.side, face.up);
    deep *= smoothstep(0.80, 0.95, abs(dot(front, normalize(cross(stepX, stepY)))));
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

// The tone averages one, so paint decides the colour and a far wall looks just like a near one.
Grain material(int layer, Face face, vec2 shift) {
    float scale = tilesPerMetre[layer];
    vec3 at = vec3(tiled(along(face, offset), along(face, origin), scale) + shift, layer);
    vec2 dx = calm * scale * along(face, stepX), dy = calm * scale * along(face, stepY);
    at.xy += sunk(layer, face, at, dx, dy);
    vec4 texel = textureGrad(materialMap, at, dx, dy), shape = textureGrad(reliefMap, at, dx, dy);
    vec3 mean = textureLod(materialMap, vec3(0.5, 0.5, layer), 16.0).rgb;
    return Grain(sqrt(texel.rgb / max(mean, 0.01)), shape.xy * 2.0 - 1.004, texel.a, 1.0 - shape.z, shape.w);
}

// Everything the light has to know about a surface besides its colour.
struct Finish {
    vec3 normal;
    float gloss, open;
};

void apply(Grain grain, Face face, inout vec3 color, inout Finish finish) {
    color *= grain.tone;
    finish = Finish(tilt(finish.normal, face, grain.slope), grain.gloss, grain.open);
}

// Geometry painted with the tag of a material. Broad stains hide the repeats of the tile.
void coat(int layer, bool bent, inout vec3 color, inout Finish finish) {
    Face face = faceOf(finish.normal, bent);
    apply(material(layer, face, vec2(0.0)), face, color, finish);
    color *= 1.0 + 0.24 * (noiseOn(face, 0.053).r - 0.5);
}

// The generated relief already encodes gaps between leaves. Fade small gaps before they alias.
void canopy(int layer, float distanceToEye, vec3 view, inout vec3 color, inout Finish finish) {
    // Project on the actual triangle, independently of the rounded crown lighting.
    Face face = faceOf(normalize(cross(stepX, stepY)), true);
    Grain leaves = material(layer, face, vec2(0.0));
    vec4 group = noiseOn(face, 0.71);
    float rim = 1.0 - abs(dot(finish.normal, view));
    vec3 bary = vec3(uv, 1.0 - uv.x - uv.y);
    float corner = smoothstep(0.35, 0.88, dot(bary, bary));
    float opening = layer == LEAVES ? 0.37 + 0.19 * rim + 0.75 * corner : 0.115 + 0.064 * rim + 0.40 * corner;
    opening += (layer == LEAVES ? 0.35 : 0.22) * (group.r - 0.5);
    float fade = 1.0 - smoothstep(24.0, 89.0, distanceToEye);
    if (leaves.height < opening * fade) discard;
    apply(leaves, face, color, finish);
    color *= 0.91 + 0.25 * group.g;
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
