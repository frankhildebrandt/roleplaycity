// Four layers of fine blades over shaded roots, with a few dry ones in between.
Sample grass(vec2 uv) {
    float lush = fbm(uv, 4, 1, 4, 0.5), depth = 0.0;
    vec3 color = mix(vec3(0.27, 0.32, 0.15), vec3(0.34, 0.40, 0.19), lush);
    for (int i = 0; i < 4; ++i) {
        Mark blade = marks(uv, 40 + 9 * i, 3 + 11 * i, vec2(1.9, 0.17), 1.2, 0.8);
        float light = (0.28 + 0.16 * float(i)) * (0.65 + 0.5 * blade.along) + 0.18 * blade.id;
        vec3 fresh = mix(vec3(0.29, 0.37, 0.16), vec3(0.60, 0.69, 0.34), light);
        color = mix(color, mix(fresh, vec3(0.70, 0.66, 0.42) * (0.5 + 0.6 * light), step(0.94, blade.id)), 0.9 * blade.cover);
        depth = mix(depth, light, blade.cover);
    }
    return Sample(color * (0.88 + 0.24 * lush), depth, 0.92, 0.60 + 0.40 * depth, 0.013);
}

// Loose crumbs of damp earth, littered with needles, straw and the odd stone.
Sample soil(vec2 uv) {
    float grit = fbm(uv, 31, 0, 5, 0.72), damp = fbm(uv, 4, 4, 3, 0.5);
    Cell crumb = cells(warp(uv, 47, 6, 0.012), ivec2(43), 1), pebble = cells(uv, ivec2(19), 12);
    float lump = step(0.4, crumb.id) * (1.0 - smoothstep(0.12, 0.46, crumb.radius));
    float stone = step(0.90, pebble.id) * (1.0 - smoothstep(0.10, 0.24, pebble.radius + 0.10 * grit));
    vec3 color = mix(vec3(0.22, 0.15, 0.10), vec3(0.68, 0.53, 0.37),
                     clamp(0.92 * grit + 0.16 * lump + 0.34 * stone - 0.30 * damp + 0.06, 0.0, 1.0));
    float height = 0.45 * grit + 0.26 * lump + 0.34 * stone;
    for (int i = 0; i < 2; ++i) {
        Mark litter = marks(uv, 27 + 14 * i, 9 + 7 * i, vec2(1.9, 0.10), 0.0, 1.0);
        color = mix(color, mix(vec3(0.33, 0.22, 0.13), vec3(0.70, 0.56, 0.36), litter.id), 0.62 * litter.cover);
        height += 0.10 * litter.cover;
    }
    return Sample(color, height, 0.94 - 0.30 * damp, 0.70 + 0.30 * smoothstep(0.25, 0.60, height), 0.014);
}

// Rounded pebbles of three sizes. The larger ones lie on top.
Sample gravel(vec2 uv) {
    float dust = fbm(uv, 48, 5, 3, 0.6), height = 0.10 * dust;
    vec3 color = mix(vec3(0.24, 0.21, 0.18), vec3(0.50, 0.46, 0.40), dust);
    for (int i = 0; i < 3; ++i) {
        Cell stone = cells(uv + 0.31 * float(i), ivec2(66 - 21 * i), 2 + 9 * i);
        float size = mix(0.34, 0.56, fract(stone.id * 13.7)), dome = 1.0 - pow(stone.radius / size, 2.0);
        if (dome <= 0.0 || stone.id > 0.92 - 0.24 * float(i)) continue;
        float tone = 0.26 + 0.52 * fract(stone.id * 7.3) + 0.24 * (dust - 0.5);
        vec3 tint = mix(vec3(0.95, 0.90, 0.82), vec3(0.84, 0.87, 0.90), fract(stone.id * 31.0));
        color = tint * tone * mix(0.62, 1.0, smoothstep(0.0, 0.45, dome));
        height = 0.16 + 0.10 * float(i) + (0.22 + 0.13 * float(i)) * sqrt(dome);
    }
    return Sample(color, height, 0.85, 0.45 + 0.55 * smoothstep(0.08, 0.40, height), 0.020);
}

// Wind ripples with a steep lee side and grains finer than the drifts.
Sample sand(vec2 uv) {
    float drift = field(uv, ivec2(4, 7), 0);
    float phase = 6.2831853 * (9.0 * uv.y + 0.95 * drift + 0.35 * field(uv, ivec2(9, 3), 5));
    float ridge = 0.5 + 0.41 * sin(phase) - 0.14 * sin(2.0 * phase);
    float grain = noise(uv, 310, 1), fleck = noise(uv, 147, 2);
    float tone = 0.38 + 0.12 * ridge + 0.26 * grain + 0.14 * fleck - 0.18 * smoothstep(0.69, 0.9, fleck);
    return Sample(mix(vec3(0.57, 0.40, 0.24), vec3(0.99, 0.91, 0.72), tone),
                  0.27 + 0.34 * ridge + 0.12 * drift + 0.05 * grain, 0.85, 0.85 + 0.15 * ridge, 0.007);
}

// Thin cracks between angular blocks. Coarse noise lets most of them close again.
float fissure(vec2 uv, ivec2 count, int seed, float width) {
    float open = smoothstep(0.54, 0.74, noise(uv, count.y + 1, seed + 5));
    return open * (1.0 - smoothstep(0.0, width * open + 0.001, cells(uv, count, seed).boundary));
}

// Weathered granite: bulges in faint beds, a few long fissures, speckled crystals and pale lichen.
Sample rock(vec2 uv) {
    vec2 bent = warp(uv, 5, 3, 0.09);
    float body = fbm(bent, 4, 0, 6, 0.58), bed = field(bent, ivec2(3, 21), 14);
    vec2 rough = warp(bent, 23, 31, 0.016);
    float crack = max(fissure(rough, ivec2(3, 5), 40, 0.06), 0.5 * fissure(rough, ivec2(9, 13), 60, 0.09));
    float speck = noise(uv, 240, 8), mica = smoothstep(0.80, 0.92, noise(uv, 170, 9));
    float lichen = smoothstep(0.58, 0.70, fbm(uv, 9, 21, 5, 0.6));
    float tone = 0.14 + 0.62 * body + 0.14 * (bed - 0.5) + 0.20 * (speck - 0.5) - 0.20 * mica - 0.30 * crack;
    vec3 color = mix(vec3(0.24, 0.23, 0.22), vec3(0.88, 0.86, 0.82), clamp(tone, 0.0, 1.0));
    color = mix(color, vec3(0.73, 0.74, 0.60), 0.38 * lichen);
    return Sample(color, 0.85 * body + 0.10 * bed + 0.03 * speck - 0.30 * crack, 0.86, 1.0 - 0.55 * crack, 0.045);
}
