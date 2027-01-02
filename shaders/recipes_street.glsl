// Broken chips of three sizes lie scattered in a rough binder, which shows between them. Chips that touched all around
// would look like paving. A few small hollows are left where one came loose. The tone stays even across the tile,
// because clouds would repeat every few steps and read as the pile of a carpet.
// Bake all scales once so distance filtering also averages the slopes and the roughness.
Sample asphalt(vec2 uv) {
    float fines = fbm(uv, 17, 3, 4, 0.63), grit = noise(uv, 230, 5), sand = noise(uv, 410, 21);
    float binder = 0.27 + 0.10 * fines + 0.18 * grit + 0.08 * sand;
    float height = binder, stone = 0.0, shade = 0.0;
    for (int i = 0; i < 3; ++i) {
        Cell chip = cells(warp(uv + 0.37 * float(i), 149, 47 + 7 * i, 0.0052), ivec2(176 - 37 * i), 1 + 9 * i);
        float size = mix(0.24, 0.60, fract(chip.id * 13.7));
        float body = step(0.34, chip.id) * smoothstep(0.0, 0.42, 1.0 - chip.radius / size);
        float pale = fract(chip.id * 7.3);
        height = mix(height, binder + 0.16 + 0.22 * pale, body);
        shade = mix(shade, pale, body);
        stone = max(stone, body);
    }
    float pit = smoothstep(0.77, 0.90, noise(uv, 97, 33)) * (1.0 - stone);
    float tone = 0.30 + stone * (0.03 + 0.30 * shade * shade) - 0.15 * pit;
    tone += 0.10 * (fines - 0.5) + 0.14 * (grit - 0.5) + 0.12 * (sand - 0.5);
    float rough = 0.956 - 0.085 * stone * shade + 0.055 * (0.5 - fines);
    vec3 color = mix(vec3(0.16, 0.16, 0.17), vec3(0.87, 0.86, 0.83), clamp(tone, 0.0, 1.0));
    return Sample(color, height - 0.22 * pit, rough, 0.84 + 0.16 * stone - 0.30 * pit, 0.0039);
}

// Air pockets and occasional spalls share one set of cells. Where the cement skin wears thin,
// fine grains of aggregate stand proud of the rough paste and catch more light.
Sample concrete(vec2 uv) {
    float cloud = fbm(uv, 5, 0, 5, 0.55), sand = fbm(uv, 90, 9, 2, 0.7) - 0.5;
    float grit = noise(uv, 233, 43) - 0.5;
    Cell pore = cells(uv, ivec2(37), 4);
    float hole = smoothstep(0.83, 0.96, pore.id - 1.15 * pore.radius);
    float spall = (1.0 - smoothstep(0.012, 0.05, pore.id)) * smoothstep(0.02, 0.20, pore.boundary)
                * (1.0 - smoothstep(0.20, 0.44, pore.radius + 0.45 * sand));
    float exposed = max(spall, 1.0 - smoothstep(0.26, 0.41, cloud + 0.16 * sand));
    float stone = exposed * smoothstep(0.15, 0.37, abs(grit)) * (1.0 - hole);
    float recess = 0.27 * spall + 0.42 * hole;
    float tone = 0.62 + 0.24 * (cloud - 0.5) + 0.23 * sand + (0.07 + 0.40 * stone) * grit - 0.64 * recess;
    float height = 0.60 + 0.27 * sand + 0.08 * grit + 0.10 * stone - recess;
    float rough = mix(0.84 + 0.14 * (0.5 - cloud) - 0.08 * sand, 0.96, spall + hole);
    return Sample(mix(vec3(0.36, 0.35, 0.33), vec3(0.88, 0.87, 0.84), clamp(tone, 0.0, 1.0)),
                  height, mix(rough, 0.72, stone), 1.0 - recess + 0.10 * stone * spall, 0.0035);
}

// The three masks share one relief. Bake the branching fissures and loose aggregate once,
// then vary their presence along the street with a much larger, independent noise field.
Sample damage(vec2 uv) {
    vec2 p = warp(warp(warp(uv, 12, 731, 0.067), 51, 49, 0.018), 194, 21, 0.006);
    Cell plate = cells(p, ivec2(6, 8), 991), flake = cells(p, ivec2(24, 21), 701);
    float grit = noise(uv, 243, 98);
    float seam = plate.boundary + 0.019 * (grit - 0.5);
    float crack = 1.0 - smoothstep(0.001, 0.039, seam);
    float chips = (1.0 - smoothstep(0.035, 0.19, seam)) * smoothstep(0.52, 0.88, flake.id);
    float rim = 1.0 - smoothstep(0.013, 0.083, flake.boundary);
    float weathered = fbm(p, 7, 77, 5, 0.64);
    float pit = smoothstep(0.607, 0.691, weathered + 0.084 * (grit - 0.5));
    float stone = 0.13 + 0.44 * grit + 0.43 * flake.id;
    float depth = 0.65 * crack + 0.35 * chips + pit * (0.53 + 0.18 * rim - 0.17 * grit);
    return Sample(vec3(crack, chips + pit * rim, pit), clamp(0.91 - depth, 0.0, 1.0), stone,
                  1.0 - 0.74 * depth, 0.0048);
}

// Paint on steel. Red holds the shade of the coat, green the spots where it has chipped off and blue the fine edge along
// which rust spreads. Only the relief comes straight from here, the colours mix where the scene knows the paint.
Sample steel(vec2 uv) {
    vec2 bent = warp(uv, 9, 811, 0.02);
    float peel = fbm(uv, 64, 823, 5, 0.78), dust = noise(uv, 610, 887) - 0.5;
    float brush = 0.6 * field(bent, ivec2(150, 3), 829) + 0.4 * field(bent, ivec2(330, 7), 839);
    Cell flake = cells(warp(uv, 67, 853, 0.014), ivec2(34, 29), 857);
    float loose = step(0.80, flake.id) * (flake.id - 0.80) / 0.20;
    float chip = loose * (1.0 - smoothstep(0.10, 0.16, flake.radius - 0.30 * loose + 0.22 * (peel - 0.5)));
    chip = smoothstep(0.02, 0.10, chip);
    Cell bubble = cells(uv, ivec2(43), 859);
    float blister = step(0.95, bubble.id) * (1.0 - smoothstep(0.10, 0.42, bubble.radius));
    Mark scrape = marks(uv, 11, 863, vec2(1.9, 0.030), 0.3, 0.35);
    float scratch = scrape.cover * step(0.70, scrape.id);
    float edge = fbm(warp(uv, 31, 877, 0.03), 13, 881, 6, 0.74);
    float tone = 0.62 + 0.30 * (peel - 0.5) + 0.11 * (brush - 0.5) + 0.05 * blister + 0.12 * scratch + 0.07 * dust;
    float height = 0.62 + 0.17 * (peel - 0.5) + 0.05 * (brush - 0.5) + 0.12 * blister - 0.34 * chip - 0.12 * scratch;
    float rough = 0.62 + 0.12 * (brush - 0.5) + 0.26 * chip + 0.12 * scratch;
    return Sample(vec3(tone, chip, edge), height, rough, 1.0 - 0.30 * chip, 0.0030);
}
