// Fine stone chips in dark binder, worn flat by the traffic.
Sample asphalt(vec2 uv) {
    float dust = fbm(uv, 13, 3, 5, 0.6), speck = noise(uv, 230, 5);
    Cell chip = cells(uv, ivec2(150), 1);
    float stone = smoothstep(0.02, 0.26, chip.boundary);
    float tone = 0.36 + stone * (0.07 + 0.20 * chip.id * chip.id) + 0.24 * (dust - 0.5) + 0.08 * (speck - 0.5);
    tone += 0.14 * step(0.985, chip.id) * stone;
    return Sample(mix(vec3(0.17, 0.17, 0.18), vec3(0.86, 0.85, 0.82), clamp(tone, 0.0, 1.0)),
                  0.45 + 0.35 * stone + 0.2 * dust, 0.88 - 0.12 * stone, 0.80 + 0.20 * stone, 0.0022);
}

// Cast concrete with faint clouds, sand in the skin and a few open pores.
Sample concrete(vec2 uv) {
    float cloud = fbm(uv, 5, 0, 5, 0.55), sandy = fbm(uv, 90, 9, 3, 0.7);
    Cell pore = cells(uv, ivec2(37), 4);
    float hole = step(0.90, pore.id) * (1.0 - smoothstep(0.04, 0.13, pore.radius));
    float tone = 0.62 + 0.42 * (cloud - 0.5) + 0.30 * (sandy - 0.5) - 0.32 * hole;
    return Sample(mix(vec3(0.36, 0.35, 0.33), vec3(0.88, 0.87, 0.84), clamp(tone, 0.0, 1.0)),
                  0.6 + 0.35 * (sandy - 0.5) - 0.5 * hole, 0.84, 1.0 - 0.5 * hole, 0.0035);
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
