// Independent heights and finishes, in the save order from character/stockings.lua.
// Metres on the taller rig, with one shared scale for the second body.
const float stockingTops[36] = float[36](
    0.142, 0.254, 0.362, 0.430, 0.501, 0.568, 0.614, 0.711, 0.662, 0.686,
    0.591, 0.790, 0.174, 0.212, 0.308, 0.397, 0.467, 0.537, 0.638, 0.747,
    1.080, 1.080, 0.484, 0.604, 0.412, 0.493,
    0.453, 0.323, 0.567, 0.513, 0.473, 0.526, 0.463, 0.655,
    0.695, 0.750
);
const float stockingWidths[16] = float[16](
    0.018, 0.042, 0.028, 0.057, 0.062, 0.072, 0.074, 0.038,
    0.060, 0.022, 0.055, 0.046, 0.032, 0.043, 0.066, 0.000
);

// Taper only the width on a low ankle. The height never changes with the chosen finish.
float stockingWidth(float top, int finish) {
    return min(stockingWidths[finish - 1], 0.028 + max(top - 0.142, 0.0) * 0.55);
}

// Filter the silhouette in angular space just like the yarn inside the cuff.
vec2 stockingScallop(int finish, float u) {
    if (finish == 10) return vec2(0.0025 * (1.0 + cos(201.06193 * u)), 32.0);
    if (finish == 7 || finish == 11 || finish == 15)
        return vec2(0.006 * (1.0 + cos(75.39822 * u)), 12.0);
    if (finish == 14) return vec2(0.009 * (1.0 + cos(50.26548 * u)), 8.0);
    return vec2(0.0);
}

// At the thigh the straps meet the shorts. Below the knee they end at a second garter.
vec3 stockingStraps(vec3 cloth, float u, float rise, vec2 pixel, float top) {
    float across = (0.18 - abs(u - 0.25)) * 0.42 - 0.13 * rise;
    float width = max(pixel.x * 0.42, pixel.y);
    float ribbon = stockingLine(across, 0.009, width) * smoothstep(-0.016 - width, -0.016 + width, rise);
    float clip = max(abs(across) - 0.013, abs(rise - 0.001) - 0.013);
    float buckle = 1.0 - smoothstep(-width, width, clip);
    float trim = stockingLine(abs(across) - 0.0065, 0.0008, width);
    if (top < 0.56) {
        float strap = stockingLine(rise - 0.063, 0.008, pixel.y);
        ribbon = max(strap, ribbon * (1.0 - smoothstep(0.063 - width, 0.063 + width, rise)));
        trim = mix(trim, stockingLine(abs(rise - 0.063) - 0.005, 0.001, pixel.y), strap);
    }
    vec3 tape = detail.rgb * (0.72 + 0.30 * trim);
    float metal = max(stockingLine(clip + 0.002, 0.0018, width),
                      stockingLine(rise - 0.002, 0.002, width)) * buckle;
    float cover = max(ribbon, buckle);
    stockingCover = max(stockingCover, cover);
    return mix(mix(cloth, tape, cover), vec3(0.88, 0.75, 0.51), metal);
}

// Work in fractions of the band so even the narrowest ankle shows the complete motif.
vec3 stockingBand(int finish, vec3 yarn, float rib, float u, float depth, float hem, float width, vec2 pixel) {
    float v = depth / width;
    float dv = pixel.y / width;
    vec3 dye = detail.rgb;
    vec3 band = dye * (0.82 + 0.20 * rib);
    if (finish == 1) {
        return dye * (0.93 - 0.25 * stockingLine(v - 0.17, 0.06, dv));
    } else if (finish == 2) {
        float ridge = stockingStripe(42.0 * u, 0.20, 42.0 * pixel.x);
        return dye * (0.73 + 0.32 * ridge);
    } else if (finish == 3) {
        return dye * (0.74 + 0.35 * sin(3.14159 * clamp(v, 0.0, 1.0)));
    } else if (finish == 4) {
        return mix(band, yarn, 0.91 * stockingLine(abs(v - 0.5) - 0.18, 0.095, dv));
    } else if (finish == 5) {
        float stripe = max(stockingLine(v - 0.5, 0.14, dv), stockingLine(abs(v - 0.5) - 0.31, 0.043, dv));
        return mix(band, yarn, 0.86 * stripe);
    } else if (finish == 6) {
        return mix(band, yarn, 0.53 * stockingLine(abs(v - 0.5) - 0.36, 0.024, dv));
    } else if (finish == 7 || finish == 15) {
        vec2 motif = vec2(12.0 * u, (v - 0.12) * 2.3);
        band = stockingLace(dye, yarn, motif, max(12.0 * pixel.x, 2.3 * dv));
        return mix(band, yarn, 0.61 * stockingLine(hem - 0.002, 0.0016, pixel.y));
    } else if (finish == 8) {
        return dye * (0.81 + 0.15 * rib);
    } else if (finish == 9) {
        vec2 stitch = vec2(12.0 * u, 1.8 * v);
        float w = 12.0 * pixel.x + 1.8 * dv;
        float braid = max(stockingStripe(stitch.x + stitch.y, 0.045, w),
                          stockingStripe(stitch.x - stitch.y, 0.045, w));
        float border = stockingLine(abs(v - 0.5) - 0.42, 0.028, dv);
        return mix(band, yarn, 0.64 * max(braid, border));
    } else if (finish == 10) {
        float picot = stockingLine(length(vec2(fract(32.0 * u) - 0.5, 2.0 * v - 0.6)) - 0.31,
                                   0.078, 32.0 * pixel.x + 2.0 * dv);
        return mix(band, yarn, 0.75 * picot);
    } else if (finish == 11) {
        vec2 q = vec2(fract(12.0 * u) - 0.5, v - 0.55);
        float w = max(12.0 * pixel.x, dv);
        float flowers = max(stockingFlower(q, w), 1.0 - smoothstep(0.06 - w, 0.06 + w, length(q)));
        return mix(band, yarn, 0.83 * flowers * (1.0 - smoothstep(0.15, 0.48, w)));
    } else if (finish == 12) {
        float diamond = abs(fract(14.0 * u) - 0.5) + abs(v - 0.5);
        float w = 14.0 * pixel.x + dv;
        float ink = stockingLine(diamond - 0.37, 0.045, w) + 0.41 * (1.0 - smoothstep(0.14 - w, 0.14 + w, diamond));
        return mix(band, yarn, 0.77 * ink * (1.0 - smoothstep(0.22, 0.63, w)));
    } else if (finish == 13) {
        float sheen = stockingLine(v - 0.29, 0.04, dv + 0.11) + 0.31 * pow(max(0.0, cos(u * 12.56637)), 6.0);
        return mix(dye * 0.82, vec3(1.0), 0.48 * sheen);
    }
    float wave = 0.5 + 0.20 * cos(50.26548 * u);
    return mix(band, yarn, 0.84 * stockingLine(abs(v - wave) - 0.127, 0.04, dv + 10.1 * pixel.x));
}
