// Two crossing trains of ripples focus the sun on shallow sand, rocks and wreckage.
vec3 waterLight(vec3 n, float visible) {
    float depth = max(0.0, SEA - position.y);
    vec2 shift = skySun.xz * depth * 0.42;
    vec2 a = texture(noiseMap, ground(0.068) + 0.068 * shift + time * vec2(0.012, -0.015)).ra;
    vec2 b = texture(noiseMap, ground(0.112) + 0.112 * shift + time * vec2(-0.016, 0.021)).ar;
    float web = 1.0 - smoothstep(0.0, 0.13, abs(a.x - b.x + (a.y - b.y) * 0.41));
    float pool = web * visible * max(n.y, 0.0) * daylight() * (1.0 - weather.x);
    return exp(-depth * vec3(0.164, 0.085, 0.06)) * vec3(0.77, 0.87, 0.90) * (0.82 + 0.54 * pool);
}

// Looking up through the moving water, the sky is brightest in the refracted cone overhead.
vec3 underside(vec3 ray, float dist) {
    vec3 deep = airColor(ray);
    vec2 a = texture(noiseMap, ground(0.057) + time * vec2(0.019, 0.006)).ra;
    vec2 b = texture(noiseMap, ground(0.124) + time * vec2(-0.013, -0.018)).ar;
    vec2 rings = rippleAt(position.xz, length(fwidth(position.xz))).xy;
    vec3 ripple = normalize(ray + vec3(a.x-b.x, 0.0, a.y-b.y) * 0.30 + 0.5 * vec3(rings.x, 0.0, rings.y));
    float cone = smoothstep(0.57, 0.73, ripple.y);
    float flash = pow(max(0.0, dot(ripple, normalize(skySun.xyz + vec3(0.0, 0.54, 0.0)))), 38.0);
    vec3 light = domeLight * (0.74 + 0.36 * b.y) + sunLight * flash * daylight();
    vec3 ceiling = mix(deep * (0.73 + 0.8 * a.x), vec3(0.43, 0.87, 0.96) * light, cone);
    return mix(ceiling, deep, hazeAt(dist * 0.72));
}
