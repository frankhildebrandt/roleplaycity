bool tagged(int value);
float lane();

struct WetPatch {
    float darkening, film, pool;
};

// Street markings have their own tag. On terrain the pale paint is part of the asphalt.
float roadPaint(vec3 color, float road) {
    if (tagged(0x1f)) return 1.0;
    return tagged(0x10) ? road * smoothstep(0.18, 0.42, luma(color)) : 0.0;
}

// Use the geometric grade and the same wheel paths as the snow. Keep the broad
// hollows of tyre spray in puffs.vs, with finer pores along the receding waterline.
WetPatch wetPatch(vec3 color, float soak, float pixel) {
    float path = lane();
    float road = min(2.0 * path, 1.0), wheels = max(2.0 * path - 1.0, 0.0);
    float grade = length(normal.xz) / max(normal.y, 0.001);
    float flatness = 1.0 - smoothstep(0.02, 0.08, grade);
    float drainage = 0.045 * (1.0 - road) + 0.035 * wheels + 0.09 * (1.0 - flatness);

    vec4 bed = noiseOn(level, 0.052), grit = noiseOn(level, 0.17);
    float depth = 0.70 * bed.r + 0.17 * bed.a + 0.13 * grit.a - 0.5 - drainage;
    float pores = grit.r - 0.5 + 0.34 * (grit.g - 0.5);
    float damp = smoothstep(0.18, 0.72, soak + 1.4 * depth + 0.55 * pores);
    damp *= smoothstep(0.0, 0.30, soak);

    float waterline = depth - 0.055 - 0.32 * (1.0 - soak);
    float edge = 0.025 + min(0.08, 0.36 * pixel);
    float rim = smoothstep(-0.11 - edge, edge, waterline + 0.13 * pores) * damp;
    float pool = smoothstep(-edge, edge, waterline) * smoothstep(0.45, 0.70, soak);
    pool *= flatness * (1.0 - cold());

    float absorb = 1.0 - 0.60 * roadPaint(color, road);
    float darkening = 0.14 * soak + (0.23 + 0.07 * road) * damp + 0.13 * rim;
    float film = mix(0.11 * damp * damp + 0.17 * rim * flatness, 0.96, pool);
    return WetPatch(darkening * absorb, film * absorb * (1.0 - 0.22 * wheels), pool);
}
