uniform sampler2D noiseMap;

// Density of a flat cloud layer. Broad banks carry round billows, whose edges fray into wisps.
float cloudAt(vec2 p) {
    float bank = texture(noiseMap, p * 0.047).r;
    vec2 drift = p + 0.55 * (bank - 0.5);
    float heap = texture(noiseMap, drift * 0.102 + 0.31).r;
    float billow = abs(2.0 * texture(noiseMap, drift * 0.094 - 0.17).a - 1.0);
    float wisp = texture(noiseMap, drift * 0.39 + 0.63).a;
    return 0.50 * bank + 0.34 * heap + 0.17 * billow + 0.10 * wisp;
}

// Where a ray from this place crosses the drifting layer. The sky and the shadows below it share one map.
vec2 cloudsAlong(vec3 ray, vec2 from) {
    return ray.xz * (1.55 / (ray.y + 0.10)) + from * 0.0012 + vec2(0.012, 0.004) * time;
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
