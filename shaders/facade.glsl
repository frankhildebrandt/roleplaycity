// Salt collects in mortar and on rough edges.
void masonry(bool salt, Grain surface, vec4 fleck, float exposure, float near, inout vec3 color, inout Finish finish) {
    float rough = 0.39 * fleck.a + 0.27 * fleck.g + 0.34 * fleck.r;
    float joint = 1.0 - smoothstep(0.23, 0.87, surface.height);
    float chalk = smoothstep(0.50, 0.77, rough + 0.19 * joint);
    float deposit = near * exposure * chalk;
    vec3 lime = salt ? vec3(0.89, 0.85, 0.76) : vec3(0.73, 0.67, 0.57);
    color = mix(color, lime, deposit * (salt ? 0.63 : 0.26));
    finish.gloss *= 1.0 - deposit;
}

// The corner pipes stand 54 cm in from a terrace's party line. Moisture rises unevenly
// from the paving, even when the street climbs a steep hill.
vec2 wetWall(vec4 stain, vec4 fleck) {
    float edge = secondary.x - abs(uv.x);
    float pipe = 1.0 - smoothstep(0.06, 0.21 + 0.23 * stain.g, abs(edge - 0.54));
    float high = 0.20 + 0.82 * stain.a + 0.30 * (fleck.r - 0.5);
    float base = 1.0 - smoothstep(high - 0.35, high + 0.16, uv.y);
    return vec2(base, pipe) * step(0.01, secondary.x);
}

// A tall noise field follows gravity, while the finer paint chips stay roughly circular.
void patina(int tag, bool bent, float dist, inout vec3 color, inout Finish finish) {
    Face face = faceOf(finish.normal, bent);
    bool salt = tag == 0x3c;
    int layer = salt ? BRICK : tag - 0x30;
    Grain surface = material(layer, face, vec2(0.0));
    vec4 stain = noiseOn(face, 0.053);
    float shade = clamp(0.48 - dot(finish.normal, vec3(0.16, 0.0, -0.37)), 0.0, 1.0);
    apply(surface, face, color, finish);
    color *= 1.0 + 0.24 * (stain.r - 0.5);
    float near = 1.0 - smoothstep(16.0, 79.0, dist);
    if (near <= 0.0) return;
    vec4 fleck = noiseOn(face, 0.69);
    float island = 0.68 * stain.a + 0.32 * fleck.r;
    vec2 wet = wetWall(stain, fleck);
    if (layer == ROOF || layer == CONCRETE) {
        float shadeMoss = smoothstep(0.56, 0.78, island + 0.16 * shade);
        float recess = 1.0 - 0.41 * surface.height;
        float moss = near * shadeMoss * recess;
        color = mix(color, vec3(0.18, 0.23, 0.12), moss * (layer == ROOF ? 0.51 : 0.83));
    }
    if (face.up.y < 0.94) return;
    vec4 streak = noiseOn(Face(face.side, 0.083 * face.up), 0.29);
    float runoff = smoothstep(0.48, 0.735, 0.55 * stain.r + 0.45 * streak.r);
    float drip = smoothstep(0.55, 0.81, streak.a) * smoothstep(0.40, 0.67, stain.a);
    color *= 1.0 - near * (runoff * vec3(0.23, 0.23, 0.19) + drip * vec3(0.20, 0.26, 0.31));
    float leak = wet.y * smoothstep(0.29, 0.62, streak.a) * (0.25 + 0.75 * stain.a);
    color *= 1.0 - near * (wet.x * 0.24 + leak * 0.36) * vec3(1.0, 0.96, 0.86);
    float bloom = max(smoothstep(0.53, 0.745, island), 0.70 * wet.x + 0.42 * leak);
    if (layer == BRICK) {
        masonry(salt, surface, fleck, min(1.0, bloom + 0.34 * wet.x), near, color, finish);
    } else if (layer == PLASTER) {
        float chip = 0.57 * island + 0.28 * fleck.a + 0.15 * streak.r + 0.075 * wet.x;
        float edge = smoothstep(0.67, 0.71, chip);
        color *= 1.0 - near * 0.24 * edge;
        color = mix(color, vec3(0.55, 0.48, 0.38) * (0.73 + 0.43 * fleck.g), near * smoothstep(0.70, 0.74, chip));
    } else if (layer == PLANKS) {
        float bare = smoothstep(0.54, 0.76, 0.38 * streak.a + 0.39 * island + 0.23 * fleck.g);
        color = mix(color, vec3(0.61, 0.53, 0.43) * surface.tone, near * bare * 0.78);
    }
}

// Blisters break through painted steel in clusters, leaving thinner rust trails below them.
void iron(bool bent, float dist, inout vec3 color, inout Finish finish) {
    float near = 1.0 - smoothstep(9.0, 62.0, dist);
    Face face = faceOf(finish.normal, bent);
    finish.gloss = 0.32;
    if (near <= 0.0) return;
    vec4 group = noiseOn(face, 0.164);
    vec4 chip = noiseOn(face, 1.58);
    vec4 flow = noiseOn(Face(face.side, 0.105 * face.up), 0.43);
    float splash = wetWall(group, chip).x;
    float rust = smoothstep(0.661, 0.764, 0.49 * group.r + 0.36 * chip.a + 0.15 * chip.r + 0.081 * splash);
    float trail = smoothstep(0.51, 0.73, flow.r) * smoothstep(0.43, 0.70, group.a);
    color *= 1.0 + near * ((group.a - 0.5) * 0.31 + (chip.g - 0.5) * 0.14);
    color *= 1.0 - near * (trail * vec3(0.12, 0.35, 0.47) + 0.22 * splash);
    vec3 oxide = mix(vec3(0.22, 0.099, 0.045), vec3(0.69, 0.35, 0.12), chip.g);
    color = mix(color, oxide, near * rust);
    finish.gloss *= 1.0 - near * rust;
}
