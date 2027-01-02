#include "waterline.glsl"

float rainfall();
bool tagged(int value);
bool isLine();

struct WetPatch {
    float darkening, film, pool;
};

// Street markings have their own tag. On terrain the pale paint is part of the asphalt.
float paleMarking(vec3 color, float road) {
    if (tagged(0x1f) && !isLine()) return 1.0;
    return tagged(0x10) || tagged(0x1f) ? road * smoothstep(0.18, 0.42, luma(color)) : 0.0;
}

// The geometric grade and the same wheel paths as the snow determine drainage.
// Rain replenishes the film only on damp asphalt, even on slopes.
// Fine pores hold moisture along the receding waterline.
WetPatch wetPatch(vec3 color, float soak, float pixel, float path) {
    float road = min(2.0 * path, 1.0), wheels = max(2.0 * path - 1.0, 0.0);
    float grade = length(normal.xz) / max(normal.y, 0.001);
    float flatness = 1.0 - smoothstep(0.02, 0.08, grade);
    float drainage = 0.045 * (1.0 - road) + WHEEL_DRAINAGE * wheels + 0.09 * (1.0 - flatness);

    vec4 bed = noiseOn(level, BED_SCALE), grit = noiseOn(level, GRIT_SCALE);
    Puddle water = fillPuddle(bed, grit, soak, drainage, pixel);
    float pores = grit.r - 0.5 + 0.34 * (grit.g - 0.5);
    float damp = smoothstep(0.18, 0.72, soak + 1.4 * water.depth + 0.55 * pores);
    damp *= smoothstep(0.0, 0.30, soak);

    float rim = smoothstep(-0.11 - water.edge, water.edge, water.line + 0.13 * pores) * damp;
    float pool = water.pool * flatness;

    float absorb = 1.0 - 0.60 * paleMarking(color, road);
    float darkening = 0.14 * soak + (0.23 + 0.07 * road) * damp + 0.13 * rim;
    float rain = rainfall() * (1.0 - cold()) * smoothstep(0.30, 0.50, path);
    float film = mix(0.11 * damp * damp + 0.17 * rim * flatness, 0.96, pool);
    film += 0.28 * rain * min(soak, damp) * (1.0 - pool);
    return WetPatch(darkening * absorb, film * absorb * (1.0 - 0.22 * wheels), pool);
}
