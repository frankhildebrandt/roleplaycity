// Top and depth of the welt, in metres on the taller rig, starting with cut 2.
const vec2 stockingWelts[12] = vec2[12](
    vec2(0.142, 0.018), vec2(0.254, 0.042), vec2(0.362, 0.028),
    vec2(0.430, 0.057), vec2(0.501, 0.043), vec2(0.585, 0.032),
    vec2(0.616, 0.062), vec2(0.672, 0.025), vec2(0.665, 0.072),
    vec2(0.668, 0.074), vec2(0.609, 0.038), vec2(0.790, 0.132)
);

float stockingCover = 0.0;

// Exposed pixels keep the original skin illumination in the studio and in the world.
bool skinSurface() {
    return surface == 1 || (surface == 16 && stockingCover < 0.5);
}

// Integrate both edges so even very narrow threads disappear gradually with distance.
float stockingLine(float d, float halfWidth, float pixel) {
    float w = max(0.00001, 0.65 * pixel);
    return smoothstep(-w, w, d + halfWidth) - smoothstep(-w, w, d - halfWidth);
}

float stockingStripe(float phase, float halfWidth, float pixel) {
    float stripe = stockingLine(fract(phase + 0.5) - 0.5, halfWidth, pixel);
    return mix(stripe, 2.0 * halfWidth, smoothstep(0.25, 0.72, pixel));
}

// Six petals with a separate centre, repeated across the jacquard and flower prints.
float stockingFlower(vec2 p, float pixel) {
    vec2 q = abs(p);
    float axis = max(q.y, dot(q, vec2(0.8660254, 0.5)));
    float petal = dot(q, q) - axis * axis + 0.25 * (axis - 0.16) * (axis - 0.16);
    return 1.0 - smoothstep(0.005 - 0.09 * pixel, 0.005 + 0.09 * pixel, petal);
}

// Opaque lace on a fine diamond ground. The scalloped silhouette is evaluated separately.
vec3 stockingLace(vec3 dye, vec3 yarn, vec2 p, float pixel) {
    float net = max(stockingStripe(3.0 * (p.x + p.y), 0.055, 3.0 * pixel),
                    stockingStripe(3.0 * (p.x - p.y), 0.055, 3.0 * pixel));
    vec2 q = fract(p) - 0.5;
    float flower = stockingFlower(q, pixel);
    float angle = atan(q.x, max(abs(q.y), 0.00001));
    float loop = stockingLine(length(q) - 0.34 - 0.041 * cos(6.0 * angle), 0.021, pixel);
    float knot = stockingLine(length(abs(q) - 0.5) - 0.102, 0.026, pixel);
    float thread = max(flower, max(loop, knot)) * (1.0 - smoothstep(0.15, 0.45, pixel));
    return mix(dye * (0.68 + 0.34 * net), yarn, 0.52 * thread + 0.10 * net);
}

// Eight radial threads joined by curved runs between the spokes.
float stockingWeb(vec2 q, float pixel) {
    float a = max(abs(q.x), abs(q.y)), b = min(abs(q.x), abs(q.y));
    float spokes = stockingLine(min(b, 0.707 * (a - b)), 0.011, pixel);
    float arc = a + 0.84 * b * (a - b) / max(a, 0.001);
    return max(spokes, stockingStripe(4.8 * arc, 0.051, 4.8 * pixel));
}

// Draw a mirrored pair of wings, including the small ears and three scallops per side.
float stockingBat(vec2 q, float pixel) {
    float x = abs(q.x);
    float upper = max(0.055 + 0.167 * smoothstep(0.06, 0.43, x), 0.164 - 1.97 * abs(x - 0.048));
    float lower = -0.194 + 0.43 * x + 0.098 * abs(sin(22.0 * x));
    lower = mix(lower, 0.235, smoothstep(0.34, 0.45, x));
    float d = max(max(lower - q.y, q.y - upper), x - 0.44);
    return 1.0 - smoothstep(-pixel, pixel, d);
}

// Paired lancets and a small rose window inside a pointed arch.
float stockingArch(vec2 q, float pixel) {
    float x = abs(q.x), y = max(q.y + 0.11, 0.0);
    float arch = abs(length(vec2(x + 0.20, y)) - 0.60);
    float inner = abs(length(vec2(abs(x - 0.18) + 0.12, y)) - 0.30);
    float rose = abs(length(q - vec2(0.0, 0.254)) - 0.083);
    float sill = max(abs(q.y + 0.445), x - 0.40);
    return stockingLine(min(min(arch, inner), min(sill, rose)), 0.017, pixel);
}

// The front column alternates waxing, full and waning moons between four-point stars.
float stockingMoon(vec2 q, float row, float pixel) {
    float phase = mod(row, 3.0) - 1.0;
    float disc = length(q) - 0.245;
    if (phase != 0.0) disc = max(disc, 0.221 - length(q - vec2(0.124 * phase, 0.035)));
    vec2 s = abs(fract(q + vec2(0.14, 0.19)) - 0.5);
    float star = 0.42 * (s.x + s.y) + 1.62 * min(s.x, s.y) - 0.060;
    return 1.0 - smoothstep(-pixel, pixel, min(disc, star));
}

float stockingGoth(int pattern, vec2 at, vec2 pixel) {
    vec2 repeat = pattern == 14 ? vec2(5.0, 15.0) : vec2(4.0, 10.0);
    vec2 tile = at * repeat + vec2(0.5, 0.0);
    if (pattern == 14) tile.x += 0.5 * floor(tile.y);
    vec2 q = fract(tile) - 0.5;
    float w = max(repeat.x * pixel.x, repeat.y * pixel.y);
    float motif;
    if (pattern == 13) motif = stockingWeb(q, w);
    else if (pattern == 14) motif = stockingBat(q, w);
    else if (pattern == 15) motif = stockingArch(q, w);
    else motif = stockingMoon(q, floor(tile.y), w);
    return mix(motif, 0.16, smoothstep(0.14, 0.48, w));
}

// Whole repeats around each leg meet at the back seam. The footprint is measured before wrapping.
vec3 stockingPrint(int pattern, vec3 dye, vec3 yarn, vec2 uvLeg, vec2 pixel) {
    float u = uvLeg.x, v = uvLeg.y;
    if (pattern == 1) return dye;
    if (pattern == 2) return mix(dye, yarn, 0.54 * stockingStripe(24.0 * u, 0.044, 24.0 * pixel.x));
    if (pattern == 3) {
        float chevron = 61.0 * v + 1.4 * abs(fract(12.0 * u) - 0.5);
        float weave = stockingStripe(chevron, 0.23, 61.0 * pixel.y + 16.8 * pixel.x);
        return mix(dye * 0.86, yarn, 0.25 * weave);
    }
    if (pattern == 4) {
        float chalk = stockingStripe(12.0 * u, 0.069, 12.0 * pixel.x);
        float pin = stockingStripe(12.0 * u + 0.15, 0.019, 12.0 * pixel.x);
        return mix(dye, yarn, 0.49 * chalk + 0.33 * pin);
    }
    if (pattern == 5) {
        float tape = stockingLine(abs(u - 0.25) - 0.025, 0.016, pixel.x);
        return mix(dye, yarn, 0.86 * tape);
    }
    if (pattern == 6) return mix(dye, yarn, 0.77 * stockingStripe(16.0 * v, 0.215, 16.0 * pixel.y));
    if (pattern == 8 || pattern == 9) {
        vec2 q = uvLeg * vec2(6.0, 15.0);
        vec2 w = pixel * vec2(6.0, 15.0);
        float x = stockingStripe(q.x, 0.24, w.x), y = stockingStripe(q.y, 0.24, w.y);
        if (pattern == 8) return mix(dye, yarn, 0.39 * (x + y));
        float gold = max(stockingStripe(q.x + 0.35, 0.024, w.x), stockingStripe(q.y + 0.35, 0.024, w.y));
        float cross = max(stockingStripe(q.x, 0.044, w.x), stockingStripe(q.y, 0.044, w.y));
        vec3 plaid = mix(dye * (1.0 - 0.27 * (x + y)), yarn, 0.34 * cross);
        return mix(plaid, vec3(0.89, 0.65, 0.31), 0.63 * gold);
    }
    vec2 q = uvLeg * vec2(8.0, 21.0);
    float w = max(8.0 * pixel.x, 21.0 * pixel.y);
    if (pattern == 12) return stockingLace(dye, yarn, q, w);
    if (pattern != 11) q.x += 0.5 * floor(q.y);
    q = fract(q) - 0.5;
    float fade = 1.0 - smoothstep(0.20, 0.52, w);
    if (pattern == 7) {
        float dotMask = 1.0 - smoothstep(0.15 - w, 0.15 + w, length(q));
        return mix(dye, yarn, 0.76 * mix(0.071, dotMask, fade));
    }
    if (pattern == 11) {
        float stem = stockingLine(q.x - 0.19 * cos(q.y * 6.2831853), 0.023, w);
        vec2 leaf = vec2(q.x + 0.12, abs(q.y) - 0.22);
        leaf.y -= 0.48 * leaf.x;
        stem = max(stem, 1.0 - smoothstep(0.076 - w, 0.076 + w, length(leaf * vec2(0.42, 1.0))));
        vec3 green = yarn.r < 0.5 ? vec3(0.14, 0.35, 0.28) : vec3(0.58, 0.75, 0.49);
        dye = mix(dye, green, 0.82 * stem * fade);
        q = (q - vec2(0.19, 0.0)) * 1.42;
        w *= 1.42;
    }
    vec3 petals = mix(dye, yarn, 0.83 * stockingFlower(q, w) * fade);
    float pollen = 1.0 - smoothstep(0.068 - w, 0.068 + w, length(q));
    vec3 heart = dye.r > dye.b + 0.12 ? vec3(1.0, 0.72, 0.28) : vec3(0.96, 0.35, 0.32);
    return mix(petals, heart, pollen * fade);
}

// Model the two crossing yarns independently. At a distance each contributes its mean coverage.
float stockingDensity(int weave, vec2 at, vec2 pixel) {
    if (weave == 2) return 0.43;
    if (weave == 3) return 0.21;
    if (weave != 4 && weave != 5) return 1.0;
    vec2 count = weave == 4 ? vec2(32.0, 72.0) : vec2(12.0, 26.0);
    float size = weave == 4 ? 0.079 : 0.050;
    vec2 q = count * at;
    float w = dot(count, pixel);
    float a = stockingStripe(q.x + q.y, size, w);
    float b = stockingStripe(q.x - q.y, size, w);
    return a + (1.0 - a) * b;
}

// Broad columns of V-shaped stitches with a thin channel between each pair.
float stockingKnit(vec2 at, vec2 pixel) {
    float column = 26.0 * at.x;
    float v = 57.0 * at.y - 1.2 * abs(fract(column) - 0.5);
    float stitch = stockingStripe(v, 0.24, 57.0 * pixel.y + 31.2 * pixel.x);
    float channel = stockingStripe(column, 0.10, 26.0 * pixel.x);
    return 0.85 + 0.41 * stitch - 0.24 * channel;
}

// The leg mesh ends at the garment. Let both ribbons meet that edge, even on a high cut.
vec3 stockingStraps(vec3 cloth, float u, float rise, vec2 pixel) {
    float across = (0.18 - abs(u - 0.25)) * 0.42 - 0.13 * rise;
    float width = max(pixel.x * 0.42, pixel.y);
    float ribbon = stockingLine(across, 0.009, width) * smoothstep(-0.016 - width, -0.016 + width, rise);
    float clip = max(abs(across) - 0.013, abs(rise - 0.001) - 0.013);
    float buckle = 1.0 - smoothstep(-width, width, clip);
    float trim = stockingLine(abs(across) - 0.0065, 0.0008, width);
    vec3 tape = detail.rgb * (0.72 + 0.30 * trim);
    float metal = max(stockingLine(clip + 0.002, 0.0018, width),
                      stockingLine(rise - 0.002, 0.002, width)) * buckle;
    float cover = max(ribbon, buckle);
    stockingCover = max(stockingCover, cover);
    return mix(mix(cloth, tape, cover), vec3(0.88, 0.75, 0.51), metal);
}

// Follow the bent shin and thigh axes in the morphed bind pose. Both ankle parts share this frame.
vec2 stockingRadial(vec3 p, bool second) {
    float bend = smoothstep(0.44, 0.60, p.y);
    float x = 0.218 - 0.10 * p.y + 0.005 * smoothstep(0.22, 0.40, p.y) - 0.020 * bend;
    float z = -0.014 + 0.014 * smoothstep(0.11, 0.35, p.y) - 0.036 * bend;
    if (second) {
        x -= 0.011 * (1.0 - smoothstep(0.10, 0.27, p.y));
        z -= 0.019 + 0.010 * bend;
    }
    vec2 radial = vec2(p.x - x, z - p.z);
    return dot(radial, radial) < 0.000001 ? vec2(0.0, 0.001) : radial;
}

// Reinforce the heel and toe. A seam across the instep needs its own screen-space width.
float stockingFoot(float across, bool second) {
    float toe = -rest.z - (second ? 0.147 : 0.158) - 0.22 * across;
    float heel = rest.z - 0.42 * rest.y + (second ? 0.026 : 0.002);
    float edge = max(toe, heel);
    float pixel = max(0.0001, fwidth(edge));
    float cap = smoothstep(-pixel, pixel, edge);
    return 1.0 - 0.22 * cap - 0.19 * stockingLine(edge, 0.0014, pixel);
}

// Keep the cuff legible even when the shaft has a print.
vec3 stockingBand(int cut, vec3 yarn, float rib, float u, float depth, float hem, vec2 pixel) {
    vec3 band = detail.rgb * (0.82 + 0.20 * rib);
    if (cut == 5 || cut == 8) {
        float stripe = stockingLine(abs(depth - 0.028) - 0.010, 0.0055, pixel.y);
        band = mix(band, yarn, 0.91 * stripe);
    } else if (cut == 10) {
        float trim = stockingLine(abs(depth - 0.036) - 0.026, 0.0017, pixel.y);
        band = mix(band, yarn, 0.53 * trim);
    } else if (cut == 11) {
        vec2 repeat = vec2(12.0 * u, (depth - 0.009) * 31.0);
        band = stockingLace(detail.rgb, yarn, repeat, max(12.0 * pixel.x, 31.0 * pixel.y));
        band = mix(band, yarn, 0.61 * stockingLine(hem - 0.002, 0.0016, pixel.y));
    } else if (cut == 13) {
        float offset = depth - 0.116;
        float inset = 1.0 - smoothstep(0.010 - pixel.y, 0.010 + pixel.y, abs(offset));
        vec2 stitch = vec2(12.0 * u, 50.0 * offset);
        float width = 12.0 * pixel.x + 50.0 * pixel.y;
        float braid = max(stockingStripe(stitch.x + stitch.y, 0.041, width),
                          stockingStripe(stitch.x - stitch.y, 0.041, width));
        float border = stockingLine(abs(offset) - 0.011, 0.0012, pixel.y);
        band = mix(band, yarn, 0.58 * max(braid * inset, border));
    }
    return band;
}

// Measure all derivatives before the per-pixel decision to keep the original skin.
vec3 stockingColor(vec3 skin) {
    int fields = int(-detail.w / 64.0);
    int cut = (fields & 15) + 1;
    int pattern = ((fields >> 4) & 15) + 1;
    bool second = (fields & 256) != 0;
    int weave = (fields >> 9) + 1;
    vec3 p = vec3(abs(rest.x), rest.yz) / (second ? 0.903 : 1.0);
    vec2 radial = stockingRadial(p, second);
    float u = atan(radial.x, radial.y) * 0.15915494;
    vec2 pixel = max(vec2(0.00001), vec2(length(fwidth(normalize(radial))) * 0.15915494, fwidth(p.y)));
    vec2 welt = stockingWelts[cut - 2];
    float depth = welt.x - p.y;
    if (cut == 2) depth -= 0.17 * radial.y;
    float scallop = cut == 11 ? 0.006 * cos(75.39822 * u) : 0.0;
    float fade = 1.0 - smoothstep(0.25, 0.72, 12.0 * pixel.x);
    float hem = cut == 11 ? depth - 0.006 - scallop * fade : depth;
    float edge = max(0.0001, 0.65 * mix(fwidth(depth), fwidth(depth - scallop), fade));
    stockingCover = smoothstep(-edge, edge, hem);
    float close = 1.0 - smoothstep(0.001, 0.004, length(fwidth(rest)));
    float knit = layerRib(p.y, 0.0024);
    float foot = stockingFoot(radial.x, second);
    if (stockingCover == 0.0 && cut != 12) return skin;

    vec3 dye = detail.rgb;
    bool pale = dot(dye, vec3(0.26, 0.63, 0.11)) > 0.52;
    vec3 yarn = pale ? vec3(0.105, 0.17, 0.255) : vec3(0.975, 0.941, 0.847);
    vec2 at = vec2(u, p.y);
    float density = stockingDensity(weave, at, pixel);
    vec3 cloth;
    if (pattern >= 13) {
        float motif = stockingGoth(pattern, at, pixel);
        bool sheer = weave >= 2 && weave <= 5;
        cloth = mix(dye, yarn, motif * (sheer ? 0.07 : 0.69));
        density = mix(density, 1.0, motif);
    } else {
        cloth = stockingPrint(pattern, dye, yarn, at, pixel);
    }
    if (weave == 6) cloth *= stockingKnit(at, pixel);
    float rib = stockingStripe(64.0 * u, 0.22, 64.0 * pixel.x) - 0.44;
    if (cut == 3 || cut == 4) cloth *= 1.0 + rib * (cut == 3 ? 0.24 : 0.12);
    float seam = stockingLine(0.5 - abs(u), 0.005, pixel.x);
    if (cut == 4 || cut == 9 || cut == 12) cloth *= 1.0 - 0.33 * seam;
    vec3 band = stockingBand(cut, yarn, rib, u, depth, hem, pixel);
    float cuff = 1.0 - smoothstep(welt.y - pixel.y, welt.y + pixel.y, depth);
    cloth = mix(cloth, band, cuff);
    cloth *= 1.0 - 0.23 * stockingLine(depth - welt.y + 0.003, 0.0011, pixel.y);
    float shaft = smoothstep(0.052, 0.105, p.y);
    stockingCover *= mix(1.0, density, shaft * (1.0 - cuff));
    if (cut == 12) cloth = stockingStraps(cloth, u, -depth, pixel);
    if (stockingCover == 0.0) return skin;
    cloth = mix(dye, cloth, shaft);
    float fibre = close > 0.0 ? tissue(rest * 770.0) * close : 0.0;
    cloth *= foot * (1.0 + 0.16 * fibre + 0.033 * knit);
    return mix(skin, cloth, stockingCover);
}
