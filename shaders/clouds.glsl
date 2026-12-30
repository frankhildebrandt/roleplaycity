uniform sampler2D noiseMap;

// Broad banks carry round billows. Their edges follow the drifted place. A higher level leaves out their finer folds.
float cloudBody(vec2 p, float level, out vec2 drift) {
    float bank = textureLod(noiseMap, p * 0.047, 0.0).r;
    drift = p + 0.55 * (bank - 0.5);
    float heap = textureLod(noiseMap, drift * 0.102 + 0.31, level).r;
    float billow = abs(2.0 * textureLod(noiseMap, drift * 0.094 - 0.17, level).a - 1.0);
    return 0.50 * bank + 0.34 * heap + 0.17 * billow;
}

// Density of a flat cloud layer, whose edges fray into wisps.
float cloudAt(vec2 p) {
    vec2 drift;
    float body = cloudBody(p, 0.0, drift);
    return body + 0.10 * texture(noiseMap, drift * 0.39 + 0.63).a;
}

// The place of the map above an observer at this time.
vec2 cloudDrift(vec2 from, float moment) {
    return from * 0.0012 + vec2(0.012, 0.004) * moment;
}

// Where a ray from this place crosses the drifting layer. The sky and the shadows below it share one map.
vec2 cloudsAlong(vec3 ray, vec2 from) {
    return ray.xz * (1.55 / (ray.y + 0.10)) + cloudDrift(from, time);
}

// The place whose weather those clouds have, in metres. The noise frays the round edge of a front.
vec2 cloudsAbove(vec3 ray, vec2 from) {
    vec2 p = cloudsAlong(ray, from);
    vec2 frayed = 1500.0 * (textureLod(noiseMap, p * 0.07, 3.0).ra - 0.5) + 900.0 * (textureLod(noiseMap, p * 0.19, 3.0).ar - 0.5);
    return from + ray.xz * (CLOUD_BASE / (ray.y + 0.10)) + frayed;
}

// Clouds begin at this density. Bad weather closes the gaps.
float cloudEdge() {
    return mix(0.555, 0.30, weather.x);
}

// Share of the sun that the clouds in the sky let through. Thin rims pass light, and a closed cover has already
// dimmed the sun as a whole.
float cloudLight() {
    float open = 1.0 - smoothstep(0.55, 1.0, weather.x);
    if (cloudShade * open <= 0.0 || sun.y <= 0.02) return 1.0;
    float edge = cloudEdge();
    float cover = smoothstep(edge - 0.06, edge + 0.07, cloudAt(cloudsAlong(sun, position.xz)));
    return 1.0 - cloudShade * open * smoothstep(0.02, 0.15, sun.y) * cover;
}
