uniform vec4 blend;
float grain(vec3 p);
float tissue(vec3 p);

// games/linden/character/cosmetics.lua mixes the colours and hands them over with their style:
// 0 lids, 1 accent on the lids and the finish of both, 2 eyeliner, 3 lips, 4 cheeks, 5 face paint, 6 brows, 7 complexion.
// All shapes work in thousandths of the face atlas, with x from the nose outwards and y downwards. One unit is close to
// a millimetre. Beside the eye the atlas is stretched, there a unit is twice as high as wide.

// Light on the make-up, read by skinLight(). Each fragment gets it from cosmetics().
float gleam = 0.0;          // oily shine
float matte = 0.0;          // powder takes the shine away
vec3 sparkle = vec3(0.0);   // tilt of a flake of glitter
float glitter = 0.0;
float fine = 0.1;           // half the width of a pixel in units of the atlas

float between(float x, float a, float b, float c, float d) {
    return smoothstep(a, b, x) * (1.0 - smoothstep(c, d, x));
}

float fill(float distanceToEdge) {
    return 1.0 - smoothstep(-fine, fine, distanceToEdge);
}

// A line from a to b whose half width changes on the way.
float stroke(vec2 p, vec2 a, vec2 b, float from, float to) {
    vec2 way = b - a;
    float t = clamp(dot(p - a, way) / dot(way, way), 0.0, 1.0);
    return length(p - a - t * way) - mix(from, to, t);
}

float spot(vec2 p, vec2 center, vec2 radius) {
    return 1.0 - smoothstep(0.0, 1.0, length((p - center) / radius));
}

void shine(float amount, float cover) {
    gleam = max(gleam, amount * cover);
}

// Every flake has its own tilt, so different ones light up as the head moves.
void flakes(vec2 p, float density, float cover) {
    vec2 at = p * density + 0.6 * vec2(tissue(vec3(p * 0.7, 2.0)), tissue(vec3(p * 0.7, 8.0)));
    vec2 cell = floor(at);
    float near = 1.0 - smoothstep(0.35, 1.1, 2.0 * fine * density);
    vec3 tilt = vec3(grain(vec3(cell, 1.0)), grain(vec3(cell, 2.0)), grain(vec3(cell, 3.0))) - 0.5;
    cover *= 1.0 - smoothstep(0.28, 0.50, length(fract(at) - 0.5 - 0.3 * tilt.yz)) * near;
    if (cover * near > glitter) {
        glitter = cover * near;
        sparkle = tilt;
    }
    shine(0.55, cover * (1.0 - 0.5 * near));
}

// The field code arrives interpolated. A 63.99999 would read as every freckle and a full beard instead of make-up.
int fieldCode() {
    return int(floor(detail.w + 0.5));
}

// Preserve the painted strands and the original transparency of uncoated lashes. The first four coats belong to the
// natural hairs. The next bit marks glued ones, two more hide the upper and the lower row. The vertex shader reads the
// length above them.
vec3 lashColor(float alpha, out float opacity) {
    int code = fieldCode(), coat = code & 15;
    bool upper = uv.y < (rest.x < 0.0 ? 0.64 : 0.40);
    if ((code >> 5 & (upper ? 1 : 2)) != 0) {
        opacity = 0.0;
        return vec3(0.0);
    }
    if ((code & 16) != 0) {
        opacity = 0.97 * smoothstep(0.05, 0.60, alpha);
        return detail.rgb;
    }
    if (coat == 0) {
        opacity = alpha * 0.58;
        return vec3(0.105, 0.063, 0.051);
    }
    float cover = coat == 1 ? 1.06 : (coat == 2 ? 1.43 : 1.13);
    opacity = min(0.91, alpha * (upper ? cover : 0.71));
    return detail.rgb;
}

// Both rigs share the arcs of the lids, including closed-eye targets. The upper one drops steeply to the outer corner.
float upperRim(float x) {
    float inner = min(x, 43.2) - 34.6, drop = clamp(x - 40.0, 0.0, 3.2);
    return 834.25 + 0.024 * inner * inner + 0.27 * drop * drop;
}

float lowerRim(float x) {
    return 841.8 - 0.012 * (x - 33.0) * (x - 33.0);
}

// One row per eyeliner. The first is the thickness above the lashes at the inner corner, in the middle and at the outer
// corner, and where the line starts. The second leads to the tip: outwards, upwards, half height of a blunt end, sag.
const vec4 lids[31] = vec4[31](
    vec4(1.1, 1.3, 1.2, 24), vec4(1.3, 1.7, 1.7, 24), vec4(1.0, 1.7, 2.2, 24), vec4(0.6, 0.9, 0.9, 23),
    vec4(0.8, 1.6, 2.6, 24), vec4(0.7, 1.1, 1.3, 24), vec4(0.8, 1.3, 1.6, 24), vec4(0.9, 1.6, 1.9, 24),
    vec4(1.5, 3.5, 4.4, 22), vec4(1.6, 3.7, 3.6, 22), vec4(0.9, 2.0, 3.0, 24), vec4(0.8, 1.6, 2.4, 24),
    vec4(1.3, 2.2, 2.6, 21), vec4(1.1, 1.9, 2.2, 22), vec4(0.8, 1.6, 2.2, 23), vec4(0.9, 1.4, 1.5, 23),
    vec4(0.7, 1.5, 2.8, 26), vec4(0.8, 1.7, 2.9, 25), vec4(0.6, 1.6, 3.0, 26), vec4(0.6, 1.5, 2.9, 26),
    vec4(0.5, 1.4, 4.0, 26), vec4(0.6, 1.2, 1.7, 24), vec4(1.1, 1.9, 2.1, 21), vec4(0.6, 1.4, 3.4, 25),
    vec4(0.8, 1.6, 2.6, 25), vec4(1.6, 2.6, 3.0, 20), vec4(0.7, 1.1, 1.4, 24), vec4(1.2, 1.2, 0.9, 20),
    vec4(1.1, 1.3, 1.4, 21), vec4(0.8, 1.3, 1.6, 24), vec4(0.8, 1.2, 1.8, 21)
);
const vec4 wings[31] = vec4[31](
    vec4(0, 0, 0, 0), vec4(0, 0, 0, 0), vec4(11, 5.4, 0, 0.7), vec4(5, 1.3, 0, 0),
    vec4(13, 4.2, 0, 0.5), vec4(11, 3.8, 0, 0.5), vec4(11, -0.7, 0, -0.5), vec4(13, 6.0, 0, 0.6),
    vec4(17, 6.6, 0, 0.4), vec4(11, 5.4, 0, 0.3), vec4(4.5, 1.7, 0.8, 0), vec4(13, 4.2, 0, 0.4),
    vec4(13, 4.4, 0, 0.5), vec4(12, 3.8, 0, 0.4), vec4(18, 0.3, 0, -0.1), vec4(3, 0.2, 0.3, 0),
    vec4(10, -2.0, 0.7, -0.4), vec4(12, 3.4, 0.2, 0), vec4(15, 3.6, 0, 0.2), vec4(10, 2.7, 1.3, 0),
    vec4(19, 7.4, 0, 0), vec4(12, 1.3, 0, -0.2), vec4(9, -1.8, 0, -0.6), vec4(17, 4.6, 0, -0.3),
    vec4(10, 3.2, 0, 0), vec4(4, 1.0, 0.8, 0), vec4(12, 4.0, 0, 0.5), vec4(0, 0, 0, 0),
    vec4(2, 0.5, 0.3, 0), vec4(10, 3.4, 0, 0.4), vec4(17, 3.4, 0, 0.3)
);
// Below the eye: start, thickness there and at the outer corner, and 1 where it joins the wing. Then the softness of the
// edge, the reach of the point at the inner corner and an ornament of its own.
const vec4 unders[31] = vec4[31](
    vec4(0), vec4(0), vec4(0), vec4(26, 0.4, 0.6, 0),
    vec4(0), vec4(0), vec4(0), vec4(0),
    vec4(0), vec4(0), vec4(0), vec4(33, 0.3, 0.8, 0),
    vec4(21, 1.2, 1.6, 1), vec4(23, 0.9, 1.1, 1), vec4(33, 0.4, 1.7, 1), vec4(31, 0.5, 2.6, 1),
    vec4(0), vec4(32, 0.3, 2.9, 1), vec4(0), vec4(0),
    vec4(0), vec4(0), vec4(0), vec4(0),
    vec4(33, 0.5, 1.5, 1), vec4(20, 1.6, 2.2, 1), vec4(0), vec4(20, 1.1, 0.0, 0),
    vec4(21, 1.1, 1.4, 1), vec4(0), vec4(36, 0.3, 0.8, 1)
);
const int TICKS = 1, SPRAY = 2, FRINGE = 3, SECOND = 4, HOLLOW = 5, PARTED = 6, SMUDGE = 7, CREASE = 8, PEARLS = 9, SPLIT = 10;
const vec3 extras[31] = vec3[31](
    vec3(0), vec3(0), vec3(0), vec3(0), vec3(0), vec3(0), vec3(0), vec3(0, 0, SECOND),
    vec3(0), vec3(0), vec3(0), vec3(0, 0, SPLIT), vec3(0, 6, 0), vec3(0, 0, PARTED), vec3(0), vec3(0),
    vec3(0), vec3(0), vec3(0, 0, TICKS), vec3(0), vec3(0, 0, SPRAY), vec3(0), vec3(0, 4.5, 0), vec3(0, 0, HOLLOW),
    vec3(1.9, 0, 0), vec3(1.5, 0, SMUDGE), vec3(0, 0, CREASE), vec3(0, 7, 0), vec3(0.6, 0, 0), vec3(0, 0, PEARLS),
    vec3(0, 7, 0)
);

// Lashes drawn onto the skin below the eye. They lean outwards and taper.
float drawnLashes(vec2 p, int kind) {
    int count = kind == TICKS ? 3 : (kind == SPRAY ? 6 : 9);
    float from = kind == TICKS ? 37.5 : (kind == SPRAY ? 26.0 : 32.0), ink = 0.0;
    for (int i = 0; i < count; i++) {
        float t = float(i) / float(count - 1), x = mix(from, 43.4, t);
        vec2 root = vec2(x, lowerRim(x) + 0.3);
        vec2 wide = vec2(mix(1.8, 0.6, smoothstep(38.0, 45.0, x)), 1.0);
        vec2 lean = vec2(0.5 + 2.1 * t, kind == FRINGE ? 3.0 : 3.4 - 0.9 * t);
        ink = max(ink, fill(stroke((p - root) * wide, vec2(0.0), lean, 0.50, 0.02)));
    }
    return ink;
}

// Measure from the lashes and compensate for the stretching of the lid as it closes. The wing keeps its place.
float linerMask(vec2 p, int style) {
    vec4 lid = lids[style], wing = wings[style], under = unders[style];
    float soft = extras[style].x, reach = extras[style].y, x = p.x, edge = max(fine, 0.12) + soft;
    int ornament = int(extras[style].z);
    float tip = 42.8 + wing.x;
    float thick = mix(mix(lid.x, lid.y, smoothstep(lid.w, 34.0, x)), lid.z, smoothstep(34.0, 40.0, x));
    thick *= smoothstep(lid.w - 2.0, lid.w + 4.0, x) / (1.0 + 2.6 * blend.x * (1.0 - smoothstep(39.0, 45.0, x)));
    float top = upperRim(x) - thick, bottom = 839.4;
    float past = 1.0, ink;
    if (wing.x > 0.0) {
        float way = clamp((x - 40.0) / (tip - 40.0), 0.0, 1.0);
        float end = 838.8 - wing.y;
        if (x > 40.0) top = mix(upperRim(40.0) - lid.z / (1.0 + 2.42 * blend.x), end - wing.z, way) + wing.w * 4.0 * way * (1.0 - way);
        way = clamp((x - 42.8) / wing.x, 0.0, 1.0);
        float corner = under.w > 0.0 ? lowerRim(42.8) + under.z : 839.0;
        if (x > 42.8) bottom = mix(corner, end + wing.z, way) + 0.6 * wing.w * 4.0 * way * (1.0 - way);
        past = 1.0 - smoothstep(tip - edge, tip + edge, x + (wing.z > 0.6 ? 0.9 * (p.y - end) : 0.0));
        float depth = min(p.y - top, bottom - p.y);
        ink = past * smoothstep(-edge, edge, depth);
        if (ornament == HOLLOW) ink *= 1.0 - smoothstep(42.8, 44.0, x) * smoothstep(0.45, 0.60, min(depth, 0.35 * (tip - 3.0 - x)));
    } else {
        ink = smoothstep(-edge, edge, min(p.y - top, bottom - p.y)) * (1.0 - smoothstep(42.0, 44.0, x));
    }
    ink *= smoothstep(lid.w - 2.5, lid.w, x);
    if (ornament == PARTED) ink *= max(1.0 - between(x, 30.6, 30.8, 36.2, 36.4), step(0.72, fract((x - 30.7) * 0.55)));
    if (under.x > 0.0 && p.y > 839.4 && x < 43.4) {
        float below = mix(under.y, under.z, smoothstep(under.x, 42.0, x)) * smoothstep(under.x - 2.0, under.x + 4.0, x);
        ink = max(ink, step(0.02, below) * smoothstep(-edge, edge, lowerRim(x) + below - p.y));
    }
    if (reach > 0.0 && x < 24.5) {
        // Both lines meet in a point beyond the inner corner.
        float t = (24.5 - x) / reach;
        float upper = mix(upperRim(24.5) - thick, 841.0, sqrt(clamp(t, 0.0, 1.0)));
        ink = step(t, 1.0) * smoothstep(-edge, edge, min(p.y - upper, mix(under.x > 0.0 ? 842.2 : 840.2, 841.4, t) - p.y));
    }
    vec2 q = vec2(0.5 * x, p.y);
    if (ornament == TICKS || ornament == SPRAY) ink = max(ink, drawnLashes(p, ornament));
    if (ornament == HOLLOW) ink = max(ink, drawnLashes(p, FRINGE));
    if (ornament == SECOND) ink = max(ink, fill(stroke(q, vec2(21.3, 837.8), vec2(27.4, 835.4), 0.75, 0.02)));
    if (ornament == SPLIT) ink = max(ink, fill(stroke(q, vec2(20.4, 841.6), vec2(24.8, 841.0), 0.7, 0.02)));
    if (ornament == CREASE) {
        float line = 829.0 + 0.020 * pow(abs(x - 33.0), 2.0) - 0.34 * max(0.0, x - 41.0) - 0.016 * pow(max(0.0, x - 41.0), 2.0)
                   - 0.9 * exp(-0.045 * (x - 44.0) * (x - 44.0));
        ink = max(ink, fill(abs(p.y - line) - 0.42 * between(x, 21.0, 27.0, 46.0, 55.0)) * between(x, 21.0, 22.0, 54.0, 55.0));
    }
    if (ornament == PEARLS) {
        float t = clamp(floor((x - 25.0) / 4.5), 0.0, 4.0), at = 27.2 + 4.5 * t;
        ink = max(ink, fill(length((p - vec2(at, lowerRim(at) + 3.4)) * vec2(mix(1.9, 0.7, t / 4.0), 1.0)) - 0.95));
    }
    if (ornament == SMUDGE) {
        vec2 eye = (p - vec2(34.5, 839.0)) / vec2(18.0, 11.0);
        ink = max(ink, 0.9 * (1.0 - smoothstep(0.52, 1.0, length(eye) + 0.12 * tissue(vec3(p * 0.3, 5.0)))));
    }
    return ink;
}

// One column per eyeshadow from the fifth style on. All heights are measured above the lashes, the fold lies at 4.8.
// Wash: strength, full up to, gone at, start at the inner corner.
const vec4 washes[20] = vec4[20](
    vec4(0.55, 5, 11, 20), vec4(0.50, 4, 10, 20), vec4(0.85, 5, 10, 17), vec4(0.45, 6, 12, 24), vec4(0.50, 7, 13, 24),
    vec4(0.75, 6, 10, 28), vec4(0.94, 6, 12, 16), vec4(0.72, 5, 11, 18), vec4(0.40, 4, 8, 21), vec4(0.92, 1, 9, 18),
    vec4(0.45, 4, 9, 20), vec4(0.40, 5, 10, 20), vec4(0.70, 6, 12, 16), vec4(0.22, 4, 9, 21), vec4(0.80, 5, 11, 18),
    vec4(0.35, 8, 13, 20), vec4(0.40, 4, 8, 28), vec4(0.40, 4, 8, 20), vec4(0.92, 6, 11, 17), vec4(0.85, 9, 16, 17)
);
// Accent: strength, middle, half width, top. Above 0.9 it ends in a clean edge.
const vec4 accents[20] = vec4[20](
    vec4(0.55, 33, 9, 5.0), vec4(0.70, 31, 10, 5.0), vec4(0.95, 33, 4.5, 6.0), vec4(0.92, 27, 11, 4.3), vec4(1.00, 32, 15, 4.3),
    vec4(0.85, 25, 10, 9.0), vec4(0.0), vec4(0.0), vec4(0.45, 30, 9, 4.6), vec4(0.0),
    vec4(0.85, 26, 9, 5.5), vec4(0.90, 33, 12, 5.0), vec4(0.0), vec4(0.0), vec4(0.35, 30, 8, 4.8),
    vec4(0.40, 32, 11, 6.0), vec4(0.0), vec4(0.25, 30, 9, 4.6), vec4(0.0), vec4(0.65, 26, 9, 8.0)
);
// Fold: strength, half width, height, darkness.
const vec4 folds[20] = vec4[20](
    vec4(0.35, 1.8, 5.2, 0.30), vec4(0.55, 1.9, 5.4, 0.35), vec4(0.45, 1.6, 5.6, 0.45), vec4(0.88, 0.8, 4.9, 0.55), vec4(0.95, 1.1, 5.2, 0.45),
    vec4(0.0), vec4(0.0), vec4(0.0), vec4(0.60, 1.5, 5.4, 0.60), vec4(0.0),
    vec4(0.25, 1.6, 5.4, 0.30), vec4(0.45, 1.6, 5.6, 0.30), vec4(0.0), vec4(0.50, 1.9, 5.4, 0.25), vec4(0.35, 1.8, 5.4, 0.20),
    vec4(0.85, 1.3, 7.6, 0.45), vec4(0.0), vec4(0.0), vec4(0.0), vec4(0.0)
);
// Outer corner: strength, start, height, darkness.
const vec4 corners[20] = vec4[20](
    vec4(0.35, 37, 6, 0.50), vec4(0.60, 37, 8, 0.45), vec4(0.55, 37, 8, 0.50), vec4(0.75, 35, 6, 0.40), vec4(0.80, 40, 8, 0.45),
    vec4(0.90, 36, 9, 0.50), vec4(0.0), vec4(0.0), vec4(0.92, 37, 7, 0.72), vec4(0.0),
    vec4(0.92, 38, 10, 0.68), vec4(0.45, 38, 7, 0.45), vec4(0.0), vec4(0.25, 38, 6, 0.40), vec4(0.40, 38, 7, 0.30),
    vec4(0.55, 38, 9, 0.50), vec4(0.92, 38, 5, 0.60), vec4(0.35, 38, 6, 0.40), vec4(0.0), vec4(0.45, 40, 10, 0.35)
);
// Lash line: strength, height. Then the strength below the eye and its depth.
const vec4 roots[20] = vec4[20](
    vec4(0.55, 2.0, 0.00, 1), vec4(0.40, 1.6, 0.35, 4), vec4(0.30, 1.4, 0.40, 4), vec4(0.30, 1.4, 0.00, 1), vec4(0.70, 1.7, 0.25, 3),
    vec4(0.35, 1.5, 0.35, 4), vec4(0.60, 2.0, 0.70, 6), vec4(0.60, 2.4, 0.60, 6), vec4(0.55, 1.8, 0.25, 3), vec4(0.70, 2.6, 0.35, 4),
    vec4(0.35, 1.5, 0.00, 1), vec4(0.45, 1.5, 0.25, 3), vec4(0.35, 1.7, 0.75, 6), vec4(0.35, 1.3, 0.00, 1), vec4(0.35, 1.4, 0.45, 5),
    vec4(0.35, 1.5, 0.00, 1), vec4(0.60, 1.5, 0.45, 4), vec4(0.35, 1.5, 0.95, 6), vec4(0.60, 2.0, 0.95, 6), vec4(0.35, 1.5, 0.50, 6)
);
// Highlight at the inner corner and below the brow, darkness of the wash, share of the accent below the eye.
const vec4 glows[20] = vec4[20](
    vec4(0.0, 0.0, 0.0, 0), vec4(0.6, 0.4, 0.0, 0), vec4(0.0, 0.2, 0.30, 0), vec4(0.0, 0.2, 0.0, 0), vec4(0.0, 0.5, 0.0, 0),
    vec4(0.5, 0.0, 0.0, 0), vec4(0.0, 0.0, 0.62, 0), vec4(0.0, 0.0, 0.25, 0), vec4(0.0, 0.2, 0.0, 0), vec4(0.0, 0.0, 0.45, 0),
    vec4(1.0, 0.4, 0.0, 0), vec4(1.0, 0.8, 0.0, 1), vec4(0.0, 0.0, 0.0, 0), vec4(0.0, 0.0, 0.0, 0), vec4(0.6, 0.3, 0.0, 0),
    vec4(0.2, 0.3, 0.0, 0), vec4(0.0, 0.0, 0.0, 0), vec4(0.3, 0.0, 0.10, 0), vec4(0.0, 0.0, 0.70, 1), vec4(0.0, 0.6, 0.0, 1)
);

// Finish: 0 matte, 1 satin, 2 shimmer, 3 glitter.
void finished(vec2 p, int finish, float cover) {
    if (finish == 0) matte = max(matte, 0.8 * cover);
    if (finish == 1) shine(0.30, cover);
    if (finish == 2) shine(1.0, cover);
    if (finish == 3) flakes(p, 2.6, cover);
}

vec3 eyeShadow(vec3 base, vec2 p, int style, float value) {
    vec3 pigment = zones[0].rgb, light = zones[1].rgb;
    vec3 deep = pigment * vec3(0.24, 0.20, 0.21);
    int finish = int(zones[1].w);
    float past = max(0.0, p.x - 43.0);
    float rise = upperRim(min(p.x, 41.0)) + 1.6 * smoothstep(40.0, 43.5, p.x) - 0.24 * past - p.y;
    float outside = 1.0 - smoothstep(48.0, 58.0, p.x);
    float above = smoothstep(-2.0, 0.5, rise) * step(p.y, 839.6 - 0.14 * past);
    vec4 wash = washes[style], accent = accents[style], fold = folds[style], corner = corners[style], root = roots[style];
    vec4 glow = glows[style];
    float cover = wash.x * above * (1.0 - smoothstep(wash.y, wash.z - 0.35 * past, rise)) * smoothstep(wash.w, wash.w + 8.0, p.x) * outside;
    base = mix(base, mix(pigment, deep, glow.z) * value, cover);
    float outer = corner.x * above * smoothstep(corner.y, corner.y + 7.0, p.x) * outside
                * (1.0 - smoothstep(0.45 * corner.z, corner.z - 0.2 * past, rise));
    base = mix(base, mix(pigment, deep, corner.w) * value, outer);
    if (accent.x > 0.0) {
        float crisp = accent.x > 0.9 ? 0.25 : 1.4;
        float lit = accent.x * above * (1.0 - smoothstep(0.45, 1.0, abs(p.x - accent.y) / accent.z)) * (1.0 - smoothstep(accent.w - crisp, accent.w + crisp, rise));
        base = mix(base, light * value * 1.08, lit);
        cover = max(cover, lit);
        shine(0.35, lit);
    }
    if (fold.x > 0.0) {
        float d = (rise - fold.z) / fold.y;
        float line = exp(-d * d) * between(p.x, 21.0, 27.0, 46.0, 55.0);
        base = mix(base, mix(pigment, deep, fold.w) * value, fold.x * line);
    }
    float lash = root.x * above * (1.0 - smoothstep(0.3 * root.y, root.y, rise)) * between(p.x, 22.0, 28.0, 46.0, 53.0);
    base = mix(base, 0.6 * deep * value, lash);
    float below = p.y - lowerRim(p.x);
    float under = root.z * smoothstep(-2.5, -0.5, below) * step(839.4, p.y) * (1.0 - smoothstep(0.3, root.w, below)) * between(p.x, 19.0, 26.0, 43.0, 51.0);
    base = mix(base, mix(mix(pigment, deep, 0.75 * glow.z), light, glow.w) * value, under);
    finished(p, finish, max(max(cover, outer), under));
    // Pale powder catches the light at the inner corner and on the bone below the brow.
    vec3 pearl = mix(vec3(1.0, 0.92, 0.82), light, 0.35) * value;
    float inner = glow.x * spot(p, vec2(23.0, 839.0), vec2(6.5, 5.0));
    float bone = glow.y * spot(p, vec2(45.0, 826.2), vec2(13.0, 3.4));
    base = mix(base, 1.12 * pearl, 0.72 * inner + 0.42 * bone);
    shine(0.8, max(inner, bone));
    return base;
}

vec3 plainShadow(vec3 base, vec2 p, float value) {
    float x = p.x - 34.6, lid = 834.25 + 0.024 * x * x - p.y;
    float side = smoothstep(18.5, 28.0, p.x) * (1.0 - smoothstep(41.0, 54.0, p.x));
    float shade = side * smoothstep(-3.2, 0.0, lid) * (1.0 - smoothstep(1.0, 12.0, lid));
    if (zones[1].w > 0.0) finished(p, int(zones[1].w), shade);
    return mix(base, zones[0].rgb * value, 0.73 * shade);
}

// Smoky eyes surround the whole lid and darken towards the lashes. Smudged ones also reach below the eye.
vec3 smokyEyes(vec3 base, vec2 p, int style, float value) {
    vec2 eye = p - vec2(34.6, 839.5);
    eye.y += 0.10 * eye.x;
    float reach = eye.y < 0.0 ? 13.0 : (style == 3 ? 15.0 : 9.5);
    float rim = length(eye / vec2(19.5, reach)) + 0.10 * tissue(vec3(p * 0.21, 3.0));
    vec3 pigment = zones[0].rgb, kohl = min(pigment, vec3(0.10, 0.085, 0.10));
    float wash = 1.0 - smoothstep(0.52, 1.02, rim);
    if (zones[1].w > 0.0) finished(p, int(zones[1].w), wash);
    base = mix(base, pigment * value, 0.86 * wash);
    return mix(base, kohl * value, 0.80 * (1.0 - smoothstep(0.40, 0.78, rim)));
}

// Tears carry the mascara down the cheek. Both sides differ in length and position.
vec3 mascaraTears(vec3 base, vec2 p, float side, float value) {
    float ink = 0.0;
    for (int i = 0; i < 3; i++) {
        vec3 seed = vec3(float(i), side, 7.0);
        float start = 27.0 + 6.2 * float(i) + 4.2 * (grain(seed) - 0.5);
        float fall = 13.0 + 36.0 * grain(seed + vec3(0.0, 0.0, 1.0));
        float t = (p.y - 843.0) / fall;
        if (t < 0.0 || t > 1.0) continue;
        float path = start + 1.8 * t + 0.55 * sin(p.y * 0.17 + float(i) * 2.1 + side);
        float width = mix(2.0, 0.75, smoothstep(0.0, 0.7, t));
        float line = 1.0 - smoothstep(0.15 * width, 1.4 * width, abs(p.x - path));
        ink = max(ink, line * (1.0 - smoothstep(0.55, 1.0, t)) * (0.72 + 0.5 * tissue(vec3(p * 0.33, 11.0))));
    }
    return mix(base, vec3(0.060, 0.050, 0.062) * value, 0.84 * clamp(ink, 0.0, 1.0));
}

// A drawn brow replaces the loose hairs. Every shape has its own half height, arch and fall of the tail.
const vec3 browShapes[5] = vec3[5](
    vec3(3.7, 0.0, 5.0), vec3(3.0, 1.2, 4.2), vec3(2.1, 3.0, 4.4), vec3(4.8, 0.2, 5.6), vec3(4.7, 1.2, 5.0)
);

// Styles: 1 filled, 2 sharp, 3 brushed up, 5 with a slit, 7 thin. Bleached and shaved ones are not drawn here.
vec3 browPaint(vec3 base, vec2 p, int style, int form, float side, float value) {
    vec3 shape = browShapes[form];
    if (style == 7) shape = vec3(1.0, shape.y + 1.4, shape.z);
    if (style == 3) shape.x += 0.7;
    float along = clamp((p.x - 10.0) / 44.0, 0.0, 1.0);
    float peak = (p.x - 40.0) / (p.x < 40.0 ? 30.0 : 15.0);
    float line = 822.6 - shape.y + (p.x < 40.0 ? 3.6 : shape.z) * peak * peak;
    // Hairs rise outwards. They roughen the edge and stay visible in the pencil until they are smaller than a pixel.
    float across = 2.6 * p.x + (style == 3 ? 0.9 : 1.6) * (p.y - line);
    float width = fwidth(across), cell = floor(across);
    float strand = mix(grain(vec3(cell, 3.0, 7.0)), grain(vec3(cell + 1.0, 3.0, 7.0)), smoothstep(0.0, 1.0, fract(across))) - 0.5;
    strand *= 1.0 - smoothstep(0.5, 1.5, width);
    float rough = style == 2 || style == 7 ? 0.15 : (style == 3 ? 2.4 : 1.3);
    float height = (shape.x + rough * strand) * (1.0 - 0.74 * smoothstep(0.52, 1.0, along));
    float edge = style == 2 || style == 7 ? 0.35 : 0.8;
    float ends = smoothstep(style == 2 ? 10.0 : 8.0, style == 2 ? 11.5 : 13.0, p.x + 0.35 * (p.y - line)) * (1.0 - smoothstep(52.0, 57.0, p.x));
    float mask = ends * (1.0 - smoothstep(height - edge, height + 0.5 * edge, abs(p.y - line)));
    if (style == 5 && side > 0.0) mask *= smoothstep(0.7, 1.1, abs(p.x - 46.0 + 0.5 * (p.y - line)));
    return mix(base, zones[6].rgb * (0.60 + (style == 3 ? 0.70 : 0.45) * strand) * value, 0.90 * mask);
}

// The wetness map also covers the inner mouth. Trace the bow and taper the color at the corners.
float lipEdge(vec2 p) {
    float bow = 2.5 * (1.0 - smoothstep(0.0, 5.8, p.x));
    float upper = 894.8 + bow + 0.0235 * p.x * p.x;
    float lower = 924.1 - 0.026 * p.x * p.x;
    return min(p.y - upper, lower - p.y);
}

// Styles: 0 satin, 1 matte, 2 gloss, 3 ombre, 4 dark pencil, 5 blurred, 6 overlined, 7 lacquer, 8 metallic, 9 glitter,
// 10 pencil alone, 11 stained in the middle.
vec3 lips(vec3 base, vec2 p, int style, bool painted, float value) {
    float edge = lipEdge(p) + (style == 6 ? 1.9 * (1.0 - smoothstep(8.0, 19.0, p.x)) : 0.0);
    float wet = 0.85 + 0.15 * secondary.y;
    float mask = smoothstep(-1.4, 1.8, edge) * wet, depth = smoothstep(0.5, 6.0, edge);
    vec3 rouge = painted ? zones[3].rgb * value : base * vec3(1.0, 0.86, 0.88);
    vec3 pencil = rouge * vec3(0.52, 0.42, 0.44);
    float strength = painted ? 0.82 : 0.30;
    if (style == 0 && !painted) return base;
    if (style == 1) { matte = max(matte, mask); strength = max(strength, 0.4) + 0.08; }
    if (style == 2) shine(1.3, mask);
    if (style == 3) { rouge = mix(pencil, 1.15 * rouge + 0.04 * value, depth); strength = 0.86; }
    if (style == 4) { rouge = mix(0.5 * pencil + 0.5 * vec3(0.22, 0.10, 0.07) * value, 1.08 * rouge, smoothstep(0.8, 3.0, edge)); strength = 0.86; }
    if (style == 5) { mask = smoothstep(-3.0, 6.0, edge) * wet; matte = max(matte, 0.8 * mask); }
    if (style == 7) { shine(2.2, mask); rouge *= 0.86; strength = max(strength, 0.90); }
    if (style == 8) { shine(1.6, mask); rouge = mix(rouge, vec3(dot(rouge, vec3(0.35, 0.54, 0.11))), 0.25) * 1.18; }
    if (style == 9) { flakes(p, 2.6, mask); shine(0.8, mask); }
    if (style == 10) { mask *= 1.0 - smoothstep(1.2, 2.6, edge); rouge = pencil; strength = 0.85; }
    if (style == 11) mask *= smoothstep(2.0, 9.0, edge);
    return mix(base, rouge, strength * mask);
}

// Placements: 0 classic, 1 apples, 2 draped to the temples, 3 sunburn, 4 below the eyes, 5 eyes, nose and chin,
// 6 lifted, 7 cheeks and nose, 8 doll, 9 below the bone.
vec3 blusher(vec3 base, vec2 p, int style, float value) {
    float mask = 0.0;
    if (style == 0) {
        vec2 cheek = p - vec2(49.0, 868.0);
        cheek.y += 0.31 * cheek.x;
        mask = p.y > 846.0 && p.y < 891.0 ? 0.22 * tint.b * (1.0 - smoothstep(0.0, 1.0, length(cheek / vec2(40.0, 21.0)))) : 0.0;
    }
    if (style == 1) mask = 0.52 * spot(p, vec2(43.0, 868.0), vec2(20.0, 17.0));
    if (style == 2) mask = 0.46 * (1.0 - smoothstep(0.0, 13.0, stroke(p, vec2(48.0, 864.0), vec2(80.0, 826.0), 0.0, 3.0)));
    if (style == 3) mask = 0.48 * (1.0 - smoothstep(0.0, 1.0, abs(p.y - 859.0) / 15.0)) * (1.0 - smoothstep(48.0, 72.0, p.x));
    if (style == 4) mask = 0.52 * spot(p, vec2(43.0, 854.0), vec2(27.0, 9.5));
    if (style == 5) mask = max(0.46 * spot(p, vec2(40.0, 852.0), vec2(24.0, 9.5)), max(0.34 * spot(p, vec2(0.0, 872.0), vec2(9.0, 8.0)), 0.30 * spot(p, vec2(0.0, 943.0), vec2(16.0, 10.0))));
    if (style == 6) mask = 0.50 * (1.0 - smoothstep(0.0, 8.5, stroke(p, vec2(54.0, 860.0), vec2(82.0, 842.0), 0.0, 1.0)));
    if (style == 7) mask = max(0.62 * spot(p, vec2(40.0, 862.0), vec2(26.0, 15.0)), 0.52 * spot(p, vec2(0.0, 866.0), vec2(16.0, 11.0)));
    if (style == 8) mask = 0.62 * (1.0 - smoothstep(0.62, 1.0, length((p - vec2(44.0, 870.0)) / vec2(13.0, 13.0))));
    if (style == 9) mask = 0.48 * (1.0 - smoothstep(0.0, 9.0, stroke(p, vec2(44.0, 880.0), vec2(82.0, 858.0), 0.0, 2.0)));
    return mix(base, zones[4].rgb * value, mask);
}

// Contour: 1 soft, 2 defined, 3 strong, 4 cheeks alone, 5 nose alone, 6 bronzer.
vec3 contour(vec3 base, vec2 p, int style) {
    float cheek = 0.85 * (1.0 - smoothstep(-2.0, 13.0, stroke(p, vec2(46.0, 885.0), vec2(90.0, 864.0), 0.0, 5.0)));
    float jaw = smoothstep(944.0, 960.0, p.y + 0.16 * p.x) * (1.0 - smoothstep(972.0, 990.0, p.y));
    float brow = smoothstep(56.0, 80.0, p.x + 0.45 * (806.0 - p.y)) * (1.0 - smoothstep(806.0, 822.0, p.y));
    float nose = 0.8 * between(p.x, 2.0, 7.5, 8.5, 16.0) * between(p.y, 828.0, 842.0, 866.0, 878.0) + 0.6 * spot(p, vec2(0.0, 880.0), vec2(9.0, 5.0));
    if (style == 4) nose = jaw = brow = 0.0;
    if (style == 5) cheek = jaw = brow = 0.0;
    if (style == 6) {
        float sun = max(max(cheek, brow), max(0.7 * jaw, spot(p, vec2(60.0, 862.0), vec2(34.0, 20.0))));
        return base * mix(vec3(1.0), vec3(0.88, 0.74, 0.62), 0.75 * max(sun, 0.5 * nose));
    }
    float amount = style == 1 ? 0.45 : (style == 3 ? 1.0 : 0.72);
    return base * mix(vec3(1.0), vec3(0.64, 0.56, 0.54), amount * clamp(max(max(cheek, 0.8 * jaw), max(0.7 * brow, 0.75 * nose)), 0.0, 1.0));
}

// Highlighter: 1 soft, 2 radiant, 3 icy, 4 gold, 5 rose, 6 glass skin.
vec3 highlighter(vec3 base, vec2 p, int style, float value) {
    float bone = 1.0 - smoothstep(-1.0, 9.5, stroke(p, vec2(56.0, 857.0), vec2(76.0, 842.0), 0.0, 1.0));
    float nose = (1.0 - smoothstep(0.0, 4.4, p.x)) * between(p.y, 838.0, 846.0, 866.0, 874.0);
    float rest = max(spot(p, vec2(2.5, 893.0), vec2(5.0, 3.4)), max(0.7 * spot(p, vec2(46.0, 826.5), vec2(12.0, 3.0)), 0.5 * spot(p, vec2(0.0, 940.0), vec2(9.0, 7.0))));
    float mask = max(bone, max(0.8 * nose, 0.8 * rest));
    if (style == 6) {
        shine(1.1, max(mask, 0.42 * (1.0 - smoothstep(60.0, 100.0, p.x))));
        return base * (1.0 + 0.10 * mask);
    }
    vec3 pearl = style == 3 ? vec3(0.86, 0.93, 1.0) : (style == 4 ? vec3(1.0, 0.82, 0.48) : (style == 5 ? vec3(1.0, 0.76, 0.76) : vec3(1.0, 0.92, 0.80)));
    shine(style == 1 ? 0.7 : 1.5, mask);
    return mix(base, 1.15 * pearl * value, (style == 1 ? 0.16 : 0.36) * mask);
}

// Foundation: 1 even, 2 powdered, 3 porcelain, 4 dewy, 5 deathly pale, 6 concealer below the eyes.
vec3 foundation(vec3 base, vec2 p, int style) {
    float face = (1.0 - smoothstep(96.0, 122.0, p.x)) * smoothstep(735.0, 765.0, p.y) * (1.0 - smoothstep(960.0, 985.0, p.y));
    float bare = face * (1.0 - smoothstep(-2.5, 0.5, lipEdge(p)));
    if (style == 6) {
        float tired = spot(p, vec2(33.0, 849.0), vec2(20.0, 11.0));
        return base * (1.0 + vec3(0.16, 0.20, 0.20) * tired);
    }
    vec3 soft = texture(texture0, uv, 3.0).rgb, sharp = texture(texture0, uv, -0.15).rgb;
    base *= mix(vec3(1.0), clamp(soft / max(sharp, vec3(0.03)), 0.6, 1.6), 0.7 * bare);
    base *= 1.0 + vec3(-0.03, 0.07, 0.08) * tint.b * bare;
    if (style == 2) matte = max(matte, bare);
    if (style == 3) base = mix(base, vec3(dot(base, vec3(0.35, 0.54, 0.11))) * vec3(1.21, 1.06, 0.97) + vec3(0.05, 0.035, 0.03), 0.42 * bare);
    if (style == 4) shine(0.6, bare);
    if (style == 5) {
        base = mix(base, (0.55 + 0.42 * dot(base, vec3(0.35, 0.54, 0.11))) * vec3(1.0, 0.97, 0.95), 0.80 * face);
        matte = max(matte, 0.7 * face);
    }
    return base;
}

#include "face_paint.glsl"

// The MakeHuman face is sideways in UV0. Mirror it across the nose. Bit six of the skin marks a painted face.
vec3 cosmetics(vec3 base) {
    vec2 p = vec2(abs(uv.y - 0.516832), uv.x) * 1000.0;
    fine = 0.5 * length(fwidth(p));
    if (p.y < 735.0 || p.y > 985.0 || p.x > 122.0) return base;
    float side = uv.y < 0.516832 ? -1.0 : 1.0;
    int skin = int(zones[7].w), brow = int(zones[6].w);
    if ((skin & 7) > 0) base = foundation(base, p, skin & 7);
    if (((skin >> 3) & 7) > 0) base = contour(base, p, (skin >> 3) & 7);
    float value = 0.36 + 1.06 * dot(base, vec3(0.35, 0.54, 0.11));
    int cheek = int(zones[4].w), mouth = int(zones[3].w), motif = int(zones[5].w), liner = int(zones[2].w);
    if (cheek > 0) base = blusher(base, p, cheek - 1, value);
    if (((skin >> 6) & 7) > 0) base = highlighter(base, p, (skin >> 6) & 7, value);
    bool eyes = p.y > 815.0 && p.y < 858.0 && p.x < 66.0;
    if (motif > 0) base = facePaint(base, p, motif, side, value, 0);
    int lid = int(zones[0].w);
    if (lid > 0 && eyes) {
        if (lid >= 5) base = eyeShadow(base, p, lid - 5, value);
        else if (lid > 1) base = smokyEyes(base, p, lid, value);
        else base = plainShadow(base, p, value);
    }
    if (lid == 4 && p.y > 843.0) base = mascaraTears(base, p, max(side, 0.0), value);
    if ((mouth & 31) > 0) base = lips(base, p, mouth & 15, (mouth & 16) != 0, value);
    if (motif > 0) base = facePaint(base, p, motif, side, value, 1);
    if (liner > 0 && eyes) base = mix(base, zones[2].rgb * value, 0.94 * linerMask(p, liner - 1));
    if ((brow & 7) > 0 && p.y > 808.0 && p.y < 836.0 && p.x < 60.0) base = browPaint(base, p, brow & 7, brow >> 3, side, value);
    return base;
}
