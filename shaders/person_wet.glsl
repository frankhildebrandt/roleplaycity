// Rain settles on shoulders and hair first and runs down from there. Eyes, lashes, glasses and props keep their look.
void soakSurface(inout vec3 base, vec3 n) {
    bool takesWater = skinSurface() || hair() || cloth() || surface == 18;
    if (soak <= 0.0 || !takesWater) return;
    wetness = clamp(1.6 * soak - 0.3 * (1.0 - n.y), 0.0, 1.0);
    // Water between the fibres lets light sink in. Skin only takes a film.
    float darker = cloth() ? 0.70 : hair() ? 0.72 : surface == 18 ? 0.84 : 0.94;
    base *= mix(1.0, darker, wetness);
}

// Beads of water stand on skin and leather. They blur into the film before they get smaller than a pixel.
float beads() {
    if (wetness <= 0.0 || cloth() || hair()) return 0.0;
    float close = 1.0 - smoothstep(0.0006, 0.0018, length(fwidth(rest)));
    return close > 0.0 ? close * wetness * smoothstep(0.16, 0.34, tissue(rest * 310.0)) : 0.0;
}

// The film mirrors a light in a tight spot. Cloth stays rough underneath and shows a wide, weak one.
float wetSheen(vec3 n, vec3 v, vec3 l) {
    if (wetness <= 0.0) return 0.0;
    float facing = max(dot(n, normalize(v + l)), 0.0);
    float spot = cloth() ? 0.07 * pow(facing, 18.0) : 0.10 * pow(facing, 40.0) + 0.34 * pow(facing, 260.0);
    return wetness * spot * smoothstep(-0.05, 0.25, dot(n, l));
}

// The sky and the street show in the film, most of all near the outline.
vec3 wetMirror(vec3 n, vec3 v, float open) {
    if (wetness <= 0.0) return vec3(0.0);
    float edge = 1.0 - clamp(dot(n, v), 0.0, 1.0);
    float share = 0.02 + 0.32 * edge * edge * edge * edge;
    return wetness * (cloth() ? 0.5 : 1.0) * share * ambientLight(reflect(-v, n), open);
}
