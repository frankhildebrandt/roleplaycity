// Chips stand proud of a rough binder. A few have come loose, leaving dark, recessed pits.
// Bake both scales once so distance filtering also averages the slopes and the roughness.
Sample asphalt(vec2 uv) {
    float fines = fbm(uv, 17, 3, 4, 0.63), grit = noise(uv, 230, 5);
    Cell chip = cells(warp(uv, 173, 47, 0.0026), ivec2(108), 1);
    float face = smoothstep(0.01, 0.26, chip.boundary);
    float pit = face * (1.0 - smoothstep(0.025, 0.085, chip.id));
    float stone = face * smoothstep(0.045, 0.19, chip.id);
    float tone = 0.30 + stone * (0.08 + 0.27 * chip.id * chip.id) - 0.17 * pit;
    tone += 0.38 * (fines - 0.5) + 0.15 * (grit - 0.5);
    float height = 0.18 + 0.32 * fines + stone * (0.22 + 0.19 * chip.id) + 0.13 * grit - 0.27 * pit;
    float rough = 0.956 - 0.085 * stone * chip.id + 0.055 * (0.5 - fines);
    vec3 color = mix(vec3(0.16, 0.16, 0.17), vec3(0.87, 0.86, 0.83), clamp(tone, 0.0, 1.0));
    return Sample(color, height, rough, 0.78 + 0.22 * stone - 0.30 * pit, 0.0039);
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
