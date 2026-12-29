// Water that runs up the beach and drains back, drawn on the sand itself.
const vec3 SPUME = vec3(0.80, 0.83, 0.83);

// Threads of foam between dark holes. More cover widens the threads until they close.
float lace(float cover, vec2 drift) {
    float broad = abs(2.0 * texture(noiseMap, ground(0.17) + drift).r - 1.0);
    float fine = abs(2.0 * texture(noiseMap, ground(0.29) - 0.7 * drift).a - 1.0);
    float web = 0.55 * broad + 0.45 * fine;
    return smoothstep(0.0, 0.25, cover) * (1.0 - smoothstep(0.42 * cover, 0.42 * cover + 0.13, web));
}

// The backwash and the next wave push the threads to and fro. Beach and sea use the same drift.
vec2 foamDrift() {
    return 0.03 * vec2(sin(0.31 * time), cos(0.23 * time));
}

// Bubbles pile up unevenly, so even closed foam shows soft hollows.
vec3 spume(float cover) {
    float piles = 0.6 * texture(noiseMap, ground(0.21) + foamDrift()).a + 0.4 * texture(noiseMap, ground(0.53)).r;
    return SPUME * mix(0.72, 1.0, smoothstep(0.30, 0.62, piles)) * mix(0.86, 1.0, cover);
}

struct Swash {
    float level, damp, rush, mark;
};

// The last five waves tell the present edge of the water and how far they have wetted the sand.
// Each one shoots up, slows down under gravity and drains back before the next arrives.
Swash swashAt(float height, float top, float pixel) {
    float cycle = surfCycle(position.xz, 0.0), number = floor(cycle), phase = cycle - number;
    Swash wash = Swash(-1.0, 0.0, 0.0, 0.0);
    for (int i = 0; i < 5; ++i) {
        float wave = number - float(i), age = phase + float(i), run = min(age / 1.5, 1.0);
        vec2 place = fract(wave * vec2(0.3719, 0.2137));
        float lobes = 0.72 * noiseOn(level, 0.013).a + 0.28 * texture(noiseMap, ground(0.043) + place).r;
        lobes = 0.6 * lobes + 0.4 * texture(noiseMap, ground(0.011) - place).r;
        float peak = top * surfStrength(wave) * (0.15 + 1.75 * lobes);
        float up = 1.0 - run / 0.36, down = (run - 0.36) / 0.64;
        float share = run < 0.36 ? 1.0 - up * up : 1.0 - down * down;
        float now = mix(-0.12, peak, share);
        if (now > wash.level) {
            wash.level = now;
            wash.rush = run < 0.36 ? 1.0 : 1.0 - smoothstep(0.0, 0.8, down);
        }
        float reached = run < 0.36 ? now : peak;
        float fresh = 1.0 - age / 5.0;
        wash.damp = max(wash.damp, fresh * smoothstep(reached + 0.02 + pixel, reached - 0.02 - pixel, height));
        float line = 1.0 - smoothstep(0.0, 0.007 + pixel, abs(height - reached));
        wash.mark = max(wash.mark, line * fresh * fresh * step(0.36, run));
    }
    return wash;
}

// Darken the damp sand, let the thin sheet mirror the sky and spread foam along its edge.
void washBeach(float dist, float exposure, inout vec3 base, inout vec3 n, inout float film, inout float gloss,
               inout vec3 sheen) {
    float height = position.y - secondary.y, near = 1.0 - smoothstep(90.0, 170.0, dist);
    float swell = seaState().x, top = mix(0.10, 0.58, swell) * exposure * near;
    if (height > top + 0.15) return;
    float pixel = max(abs(dFdx(height)), abs(dFdy(height)));
    Swash wash = swashAt(height, top, pixel);
    float deep = wash.level - height;
    float sheet = smoothstep(-pixel, 0.012 + pixel, deep);
    float damp = max(max(wash.damp, sheet), 1.0 - smoothstep(0.02, 0.07, height));
    base *= mix(1.0, 0.42, damp);
    float edge = exp2(-deep * deep / (0.00030 + pixel * pixel)) * mix(0.35, 1.0, wash.rush);
    float apron = surfApron(position.xz);
    float cover = sheet * mix(apron, 0.30 + 0.45 * wash.rush, exp2(-14.0 * max(deep, 0.0)));
    vec2 drift = foamDrift();
    float foam = max(edge * (0.35 + 0.65 * lace(0.8, drift)) * step(-pixel, deep), lace(cover, drift));
    foam = max(foam, 0.45 * wash.mark * lace(0.6, vec2(0.0)));
    foam *= smoothstep(0.05, 0.25, exposure);
    vec2 ripple = (noiseOn(level, 0.61).ra - 0.5) * 0.10 * sheet;
    n = normalize(mix(n, vec3(0.0, 1.0, 0.0), 0.85 * damp) + vec3(ripple.x, 0.0, ripple.y));
    base = mix(base, spume(foam), foam);
    film = max(film, max(0.92 * sheet, 0.42 * damp * damp)) * (1.0 - foam);
    gloss = mix(gloss, mix(0.62, 0.90, sheet), damp);
    sheen *= 1.0 - damp;
}
