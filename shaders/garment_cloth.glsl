// Cloth chosen for a garment, independent of its cut, dye and print. The order matches character/materials.lua.
const int FINE = 1, JERSEY = 2, POLYESTER = 3, LINEN = 4, DENIM = 5, VELVET = 6, SATIN = 7, SILK = 8, FINE_KNIT = 9,
    KNIT = 10, HEAVY_KNIT = 11, CROCHET = 12, FINE_NET = 13, NET = 14, WIDE_NET = 15, FLORAL = 16, VINES = 17,
    DOTTED = 18, DIAMONDS = 19, LEATHER = 20, LACQUER = 21, LATEX = 22, CHAIN = 23;

// Strength and tightness of the highlight, mirrored surroundings and loose fibres.
const vec4 clothOptics[24] = vec4[24](
    vec4(0.00,   1.0, 0.00, 1.0), vec4(0.04,  12.0, 0.00, 0.5), vec4(0.00,   1.0, 0.00, 1.0),
    vec4(0.13,  26.0, 0.05, 0.0), vec4(0.00,   1.0, 0.00, 1.0), vec4(0.02,   9.0, 0.00, 0.6),
    vec4(0.00,   1.0, 0.00, 3.4), vec4(0.34,  16.0, 0.10, 0.0), vec4(0.17,   9.0, 0.05, 0.3),
    vec4(0.00,   1.0, 0.00, 1.3), vec4(0.00,   1.0, 0.00, 1.7), vec4(0.00,   1.0, 0.00, 2.2),
    vec4(0.00,   1.0, 0.00, 1.0), vec4(0.05,  20.0, 0.00, 0.0), vec4(0.05,  20.0, 0.00, 0.0),
    vec4(0.05,  20.0, 0.00, 0.0), vec4(0.07,  18.0, 0.00, 0.2), vec4(0.07,  18.0, 0.00, 0.2),
    vec4(0.07,  18.0, 0.00, 0.2), vec4(0.07,  18.0, 0.00, 0.2), vec4(0.26,  22.0, 0.16, 0.0),
    vec4(1.10, 210.0, 0.62, 0.0), vec4(0.62,  64.0, 0.36, 0.0), vec4(1.30,  46.0, 0.55, 0.0));

// The dye carries both choices in its fourth byte, counted down from 255.
int clothCode() {
    return surface == 15 ? 255 - int(colDiffuse.a * 255.0 + 0.5) : 0;
}

int material() {
    return min(clothCode() & 31, 23);
}

// Share of the layer below for each step of the slider.
float sheerness() {
    return float[6](0.0, 0.15, 0.30, 0.45, 0.60, 0.80)[min(clothCode() >> 5, 5)];
}

vec4 optics() {
    return clothOptics[material()];
}

float softNoise(vec2 p) {
    return tissue(vec3(p, 7.3));
}

// Fade a detail before it gets smaller than two pixels.
float resolved(float size) {
    return 1.0 - smoothstep(0.35, 1.0, max(length(dFdx(rest)), length(dFdy(rest))) / size);
}

#include "openwork.glsl"

// One face of plain knitting. The size counts from a loop of 8.8 millimetres.
vec3 knitted(vec2 p, float size) {
    vec2 loop = p / (size * vec2(0.0088, 0.0066));
    float across = abs(fract(loop.x) - 0.5) * 2.0;
    float stitch = abs(fract(loop.y + 0.62 * across) - 0.5) * 2.0;
    float yarn = sqrt(max(0.0, 1.0 - across * across));
    float close = resolved(size * 0.0066);
    float column = 0.72 * yarn + 0.28 * smoothstep(0.1, 0.8, stitch) * yarn;
    return vec3(0.0012 * size * column * close, close * (0.34 * column - 0.24), 1.0);
}

// Relief in metres, shade and share of thread of the cloth on one plane, with the grain along the second axis.
vec3 clothWeave(int cloth, vec2 p) {
    if (openwork(cloth)) return openWeave(cloth, p);
    if (cloth == LINEN) {
        float slub = softNoise(p * vec2(900.0, 38.0)) + softNoise(p.yx * vec2(820.0, 34.0) + 5.0);
        float thread = cos(p.x * 3696.0) * cos(p.y * 3696.0);
        return vec3(0.00022 * slub + 0.00007 * thread * resolved(0.0017), 0.26 * slub * resolved(0.0028), 1.0);
    }
    if (cloth == FINE_KNIT) return knitted(p, 0.42);
    if (cloth == KNIT) return knitted(p, 1.0);
    if (cloth == HEAVY_KNIT) return knitted(p, 2.3);
    if (cloth == DENIM) {
        float twill = cos((p.x + 1.25 * p.y) * 2900.0) * resolved(0.0022);
        float slub = softNoise(p * vec2(620.0, 21.0));
        return vec3(0.00006 * twill, 0.10 * twill + 0.34 * slub * resolved(0.0032), 1.0);
    }
    if (cloth == JERSEY) return vec3(vec2(0.00004, 0.05) * cos(p.x * 4190.0) * resolved(0.0015), 1.0);
    if (cloth == LEATHER) {
        float grain = abs(softNoise(p * 420.0)) + 0.5 * abs(softNoise(p * 930.0));
        float crease = softNoise(p * vec2(38.0, 74.0));
        float close = resolved(0.0024);
        return vec3(0.00045 * grain * close + 0.0011 * crease, 0.24 * (grain - 0.17) * close, 1.0);
    }
    return vec3(0.0, 0.0, 1.0);
}

// Pile and films have no threads, so their soft folds run through the bind pose without a direction.
vec2 weaveFolds(int cloth) {
    if (cloth == VELVET) return vec2(0.0, 0.30 * tissue(rest * vec3(48.0, 21.0, 48.0)));
    if (cloth == LACQUER) return vec2(0.0008 * tissue(rest * vec3(24.0, 43.0, 24.0)), 0.0);
    if (cloth == POLYESTER) return vec2(0.0004 * tissue(rest * vec3(61.0, 27.0, 61.0)), 0.0);
    if (cloth == SILK) return vec2(0.0007 * tissue(rest * vec3(46.0, 15.0, 46.0)), 0.0);
    return vec2(0.0);
}

// Length along a round surface from the point that faces forwards or backwards. Beyond the width of the body only
// the angle counts. A flared skirt spreads its pattern evenly towards the hem, whatever its folds do.
float around(vec2 axis) {
    return sign(axis.x) * min(length(axis), 0.18) * atan(abs(axis.x), max(abs(axis.y), 1e-5));
}

// Below the crotch, cloth close to the body runs around each leg. Skirts hang further out in front and behind.
float legShare(float depth) {
    return (1.0 - smoothstep(0.74, 0.88, rest.y)) * (1.0 - smoothstep(0.12, 0.17, abs(depth)));
}

// Wrap one length of cloth around the body, or around the arm on a sleeve. Front and back mirror each other at the
// sides, so every pattern meets itself there.
vec2 clothWrap() {
    float side = rest.x < 0.0 ? -1.0 : 1.0;
    vec3 p = rest;
    float depth = 1.35;
    // The arm leans outwards in the bind pose. The grain turns at the armhole seam. Wide skirts flare below the wrists.
    if (rest.y > 0.98 && abs(rest.x) >= 0.183 + 0.42 * max(0.0, 1.404 - rest.y)) {
        p.xy = vec2(0.74 * rest.x * side + 0.67 * rest.y - 1.03, 0.74 * rest.y - 0.67 * rest.x * side);
        p.x *= side;
        depth = 1.0;
    }
    vec2 axis = vec2(p.x, depth * (p.z + 0.025));
    // The inside of a leg needs more cloth than the body wrap has there.
    vec2 inner = vec2(min(0.0, side * axis.x - 0.095 - 0.115 * (0.85 - rest.y)), axis.y);
    float extra = side * (around(inner) - inner.x) * legShare(axis.y);
    return vec2(around(axis) + extra, p.y);
}

// Share of this point that thread covers. Only the holes of an open cloth lower it.
float threads = 1.0;

// Hems, collars, sequins and other trims are sewn from closed cloth.
bool trimmed() {
    float role = round(secondary.x);
    return role >= 1.0 && role <= 5.0;
}

bool holed() {
    return openwork(material()) && !trimmed();
}

// Weave the chosen cloth into the dye and the relief of the garment.
void clothSurface(inout vec3 base, inout vec3 n) {
    int cloth = material();
    if (cloth == 0 || int(round(secondary.x)) == 4 || (openwork(cloth) && !holed())) return;
    vec2 p = clothWrap();
    // Only the shoulders face upwards. Their cloth lies flat.
    vec3 facing = abs(normalize(cross(dFdx(rest), dFdy(rest)) + 1e-20));
    float level = smoothstep(0.80, 0.86, facing.y);
    vec3 weave = clothWeave(cloth, p);
    if (level > 0.0) weave = mix(weave, clothWeave(cloth, rest.xz), level);
    weave.xy += weaveFolds(cloth);
    threads = weave.z;
    n = dented(n, weave.x);
    base *= 1.0 + weave.y;
    if (cloth == DENIM) base = mix(base, vec3(luma(base)) * 1.25 + 0.05, 0.22);
    if (cloth == VELVET) base *= 0.80;
    if (cloth >= LEATHER && cloth <= LATEX) base *= 0.84;
}

// Satin and silk stretch the highlight across the threads. Lacquer adds a wide glow around its sharp one.
vec3 clothShine(vec3 base, vec3 n, vec3 v, vec3 l) {
    vec4 look = optics();
    if (look.x == 0.0) return vec3(0.0);
    int cloth = material();
    vec3 h = normalize(l + v);
    float facing = max(dot(n, h), 0.0);
    float spot = pow(facing, look.y);
    if (cloth == SATIN || cloth == SILK) {
        vec3 weft = dFdy(offset) * dFdx(rest.y) - dFdx(offset) * dFdy(rest.y);
        vec3 across = weft - n * dot(n, weft);
        float slope = dot(h, across);
        float band = exp(-30.0 * slope * slope / max(dot(across, across), 1e-18));
        spot = 0.45 * spot + 0.85 * pow(facing, 5.0) * band;
    }
    if (cloth == LACQUER || cloth == LATEX) spot += 0.10 * pow(facing, 14.0);
    vec3 hue = cloth == SATIN || cloth == SILK || cloth == CHAIN ? mix(vec3(1.0), base, 0.45) : vec3(0.96, 0.98, 1.0);
    return look.x * threads * spot * smoothstep(-0.05, 0.25, dot(n, l)) * hue;
}

// Share of the surroundings that a smooth cloth mirrors.
float clothMirror(vec3 n, vec3 v) {
    float edge = 1.0 - clamp(dot(n, v), 0.0, 1.0);
    return threads * optics().z * (0.12 + 0.88 * edge * edge * edge);
}

// Two tall softboxes stand beside the figure in the portrait and in the wardrobe.
vec3 studioMirror(vec3 n, vec3 v) {
    vec3 ray = reflect(-v, n);
    float left = smoothstep(0.62, 0.98, dot(ray, normalize(vec3(0.72, 0.30, -0.62))));
    float right = smoothstep(0.70, 0.99, dot(ray, normalize(vec3(-0.80, 0.20, 0.10))));
    vec3 room = mix(vec3(0.10, 0.13, 0.15), vec3(0.42, 0.50, 0.55), smoothstep(-0.5, 0.9, ray.y));
    return room + 1.20 * left * left + 1.40 * right * right;
}
