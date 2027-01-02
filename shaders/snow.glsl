// Tyres and salt keep the lanes of a road free, and little stays lying between them.
float lane() {
    if (tagged(0x10) && uv.x < 0.0) {
        float wheel = 1.0 - smoothstep(0.30, 0.62, abs(abs(abs(uv.y) - 1.95) - 0.74));
        float road = smoothstep(-1.85, -1.23, secondary.y);
        return mix(0.25, mix(0.50, 1.0, wheel), road) * (1.0 - smoothstep(-0.35, 0.0, uv.x));
    }
    if (tagged(0x1f)) return isLine() ? 0.5 : 0.55;
    if (!tagged(0x14) || tint.r >= 0.6) return 0.0;
    if (cityRoad()) return 0.5;
    float track = abs(abs(mod(position.z + 11.5, 48.0) - 24.0) - 1.56);
    return mix(0.50, 1.0, smoothstep(0.27, 0.36, tint.r) * (1.0 - smoothstep(0.20, 0.62, abs(track - 0.76))));
}

// The waves wash it off the beach.
float ashore() {
    bool beach = tagged(0x10) && uv.x > 8.0 && secondary.y < -2.0;
    return beach ? smoothstep(0.6, 1.2, position.y - secondary.y) : 1.0;
}

// Leaves let much of it slip through. It lies on the crowns in lumps.
float crowned(vec3 n) {
    float lumps = 0.5 * noiseOn(level, 0.43).r + 0.5 * noiseOn(level, 1.7).a;
    return 0.85 * smoothstep(0.62, 1.05, snow * smoothstep(-0.75, 0.90, n.y) + 0.9 * (lumps - 0.35));
}

// Hoar frost of a cold night on lawns, benches and roofs. The sun takes it away in the morning.
float rime(vec3 n, float free, float sheltered) {
    float night = 1.0 - smoothstep(0.05, 0.38, skySun.y);
    float crystals = smoothstep(0.30, 0.62, 0.6 * noiseOn(level, 3.7).r + 0.4 * noiseOn(level, 0.31).a);
    return 0.5 * cold() * night * crystals * smoothstep(0.1, 0.8, n.y) * (1.0 - sheltered) * step(free, 0.3);
}

// The edges of kerbs and slabs are thinner than a pixel from afar and would blink between white ground. Snow fills them,
// and it always hides joints that stand out by millimetres.
// Models and the streets of the town stand at a height of zero.
vec3 kerbed(vec3 n, bool ground, float dist) {
    float height = abs(rest.y), filled = height < 0.02 ? 1.0 : smoothstep(25.0, 50.0, dist);
    return ground || height < 0.12 ? normalize(mix(n, vec3(0.0, 1.0, 0.0), filled)) : n;
}

// Share of a surface that lies under snow. A thin cover leaves gaps, first in lee and hollows it closes. Steep places,
// shelter and the wash of the waves stay free. A vehicle tells below zero which share it has lost on its way.
float snowOn(vec3 n, bool leaf, float free, float hollow, float sheltered) {
    if (snow <= 0.0 || pass > 1 || submerged()) return 0.0;
    float frosted = rime(n, free, sheltered);
    if (leaf && !tagged(BLADE)) return max(crowned(n) * (1.0 - sheltered), frosted);
    float hold = smoothstep(0.30, 0.72, n.y) * (1.0 - sheltered) * ashore();
    if (vehicles && weathered.x < 0.0) hold *= (1.0 + weathered.x) * outside(restNormal(n), tagged(0x3d));
    float depth = hold * (1.0 - free) * clamp(snow * (0.85 + 0.35 * weather.w), 0.0, 1.0);
    if (vehicles && weathered.x < 0.0) frosted *= 1.0 + weathered.x;
    if (depth <= 0.0) return frosted;
    float uneven = 0.55 * noiseOn(level, 0.13).r + 0.45 * noiseOn(level, 0.71).a + 0.22 * (hollow - 1.0);
    return max(smoothstep(uneven - 0.09, uneven + 0.09, 1.02 * depth) * smoothstep(0.0, 0.2, depth), frosted);
}

// Lay the snow over a surface. It rounds off what is below, and on roads it turns grey.
void snowed(float amount, float free, vec3 below, inout vec3 base, inout Finish finish) {
    vec4 drift = noiseOn(level, 0.37), grit = noiseOn(level, 2.9);
    vec3 fresh = vec3(0.78, 0.82, 0.88) * (0.94 + 0.12 * grit.r);
    base = mix(base, mix(fresh, vec3(0.30, 0.29, 0.28), 0.75 * free), amount);
    vec3 soft = normalize(below + 0.16 * vec3(drift.r - 0.5, 0.0, drift.a - 0.5) + 0.10 * vec3(grit.g - 0.5, 0.0, grit.a - 0.5));
    finish.normal = normalize(mix(finish.normal, soft, 0.85 * amount));
    finish.gloss = mix(finish.gloss, 0.12, amount);
    finish.open = mix(finish.open, 1.0, amount);
}
