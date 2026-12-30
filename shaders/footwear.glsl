// Solid spots of uneven size sit in a loose lattice around the boot. The bind pose keeps them round
// across the toe and shin, where a flat print would stretch. The second value is the warm halo around each spot.
vec2 leopardSpots(vec3 p) {
    p += 0.17 * sin(p.yzx * 2.3) + 0.06 * sin(p.zxy * 7.1);
    vec3 base = floor(p - 0.5);
    float nearest = 1.0;
    for (int i = 0; i < 8; i++) {
        vec3 cell = base + vec3(i & 1, (i >> 1) & 1, i >> 2);
        vec4 id = fract(sin(vec4(dot(cell, vec3(12.99, 78.23, 37.72)), dot(cell, vec3(39.35, 11.14, 83.16)),
                                 dot(cell, vec3(73.16, 52.24, 9.15)), dot(cell, vec3(26.65, 61.71, 45.43)))) * 437.585);
        vec3 from = p - cell - 0.5 - 0.44 * (id.xyz - 0.5);
        float along = dot(from, normalize(id.zxy - 0.5 + vec3(0.0, 0.01, 0.0)));
        nearest = min(nearest, sqrt(max(dot(from, from) - 0.55 * along * along, 0.0)) - 0.31 - 0.16 * id.w);
    }
    float soft = clamp(0.7 * fwidth(nearest), 0.02, 0.4);
    return 1.0 - smoothstep(vec2(-soft, 0.0), vec2(soft, 0.42), vec2(nearest));
}

// TEXCOORD_1.x stores the panel type, shared by every shoe on both rigs.
vec3 shoeColor() {
    if (pass == 1) return vec3(1.0);
    int role = int(round(secondary.x));
    vec3 dye = colDiffuse.rgb;
    vec3 accent = detail.rgb;
    vec2 weave = uv * 18.0;
    vec2 dx = dFdx(weave), dy = dFdy(weave);
    if (role == 2) return mix(vec3(0.083, 0.081, 0.089), dye, 0.08);
    if (role == 3) return mix(accent, vec3(0.98, 0.96, 0.89), 0.64);
    if (role == 4) return vec3(0.63, 0.66, 0.70);
    if (role == 5) return mix(vec3(0.11, 0.085, 0.076), dye, 0.21);
    if (role == 6) return vec3(0.91, 0.89, 0.84);
    if (role == 7) return vec3(0.66, 0.42, 0.22);
    if (role == 8) return dye * 0.64;
    if (role == 9) return vec3(0.91, 0.68, 0.27);
    float grain = fabricMask(texture0, fabricTiles[0], weave, dx, dy).b - 0.5;
    if ((int(detail.w) & 1023) == 257) {
        int pattern = int(detail.w) >> 10;
        if (role == 1 && (pattern & 1) != 0) {
            vec3 ink = fabricMask(texture0, fabricTiles[117], weave * 1.4, dx * 1.4, dy * 1.4);
            return mix(accent, vec3(1.0, 0.94, 0.79), smoothstep(0.13, 0.72, ink.r + ink.g));
        }
        if (role == 0 && (pattern & 2) != 0) {
            float field = uv.y + 0.003 * sin(42.0 * uv.x + 0.25 * sin(75.0 * uv.y));
            return dye * (1.0 + 0.11 * layerRib(field, 0.005) + 0.07 * layerRib(field, 0.013));
        }
    }
    if (int(detail.w) == 258 && role < 2) {
        // The accent warms the main dye around the spots, which always stay a dark brown.
        vec2 spots = leopardSpots(rest * 56.0);
        vec3 pelt = mix(dye, accent, 0.30 + 0.45 * spots.y) * (0.94 + 0.55 * grain);
        return mix(pelt, vec3(0.062, 0.039, 0.030), spots.x);
    }
    float cut = detail.w;
    bool canvas = cut <= 6.0 || cut == 26.0 || (cut >= 98.0 && cut <= 115.0) ||
        (cut >= 175.0 && cut <= 179.0) || cut == 186.0 || cut == 187.0 || cut == 192.0;
    // Harness finishes: leather 301, patent 302, latex 303 and suede 304.
    float textureStrength = canvas || cut == 304.0 ? 1.15 : cut == 302.0 || cut == 303.0 ? 0.0 : 0.42;
    return (role == 1 ? accent : dye) * (1.0 + grain * textureStrength);
}

// Keep rubber matte, with narrower highlights on dress leather and the metal hardware.
float shoeGloss(vec3 n, vec3 v, vec3 l) {
    int role = int(round(secondary.x));
    float cut = detail.w;
    bool harness = cut >= 301.0 && cut <= 304.0;
    bool metal = role == 4 || role == 9 || harness && role == 1;
    bool boot = cut == 59.0 || cut == 61.0 || cut == 64.0 || cut == 65.0 || cut == 67.0 || cut == 148.0;
    bool dress = (cut >= 68.0 && cut <= 82.0) || (cut >= 116.0 && cut <= 121.0) || cut == 128.0 ||
        (cut >= 165.0 && cut <= 172.0);
    bool polished = (role < 2 || role == 8) &&
        (boot || dress || harness && cut != 304.0 || (cut >= 9.0 && cut <= 12.0) || cut == 17.0 || (cut >= 27.0 && cut <= 29.0));
    if (!metal && !polished) return 0.0;
    float light = clamp(dot(n, l) * 4.0, 0.0, 1.0);
    float reflection = max(dot(n, normalize(l + v)), 0.0);
    if (cut == 168.0 && role == 0 || cut == 302.0 && !metal) return light * 0.46 * pow(reflection, 65.0);
    if (cut == 303.0 && !metal) return light * 0.34 * pow(reflection, 24.0);
    return light * (metal ? 0.64 : 0.22) * pow(reflection, metal ? 76.0 : 38.0);
}
