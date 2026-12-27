float stars(vec3 ray) {
    vec2 p = ray.xz * (255.0 / (0.85 + ray.y));
    vec2 cell = floor(p);
    vec2 jitter = vec2(grain(cell), grain(cell + 71.9));
    float spot = 1.0 - smoothstep(0.006, 0.055, dot(fract(p) - jitter, fract(p) - jitter));
    return spot * smoothstep(0.977, 1.0, grain(cell + 39.2));
}

// Density of a flat cloud layer. Broad banks carry round billows, whose edges fray into wisps.
float cloudAt(vec2 p) {
    float bank = texture(noiseMap, p * 0.047).r;
    vec2 drift = p + 0.55 * (bank - 0.5);
    float heap = texture(noiseMap, drift * 0.102 + 0.31).r;
    float billow = abs(2.0 * texture(noiseMap, drift * 0.094 - 0.17).a - 1.0);
    float wisp = texture(noiseMap, drift * 0.39 + 0.63).a;
    return 0.50 * bank + 0.34 * heap + 0.17 * billow + 0.10 * wisp;
}

// A second sample toward the sun tells how much cloud the light has to cross.
vec4 cloudColor(vec3 ray, float toward) {
    vec2 p = ray.xz * (1.55 / (ray.y + 0.10)) + eye.xz * 0.0012 + vec2(0.006, 0.002) * time;
    float density = cloudAt(p);
    float threshold = mix(0.555, 0.30, weather.x);
    float cover = smoothstep(threshold - 0.01, threshold + 0.13, density);
    cover = mix(cover, 1.0, smoothstep(0.55, 1.0, weather.x));
    vec2 lit = normalize(skySun.xz + 0.0001) * 0.34;
    float shade = 1.0 - exp(-1.5 * max((cloudAt(p + lit) - threshold) * 5.2 + 0.45 * cover, 0.0));
    float rim = pow(toward, 9.0) * (1.0 - cover);
    vec3 body = domeLight * mix(1.05, 0.52, shade) + airLight * 0.30;
    vec3 direct = sunLight * (0.40 * (1.0 - 0.82 * shade) + 1.1 * rim);
    vec3 overcast = airLight * (0.80 + 1.05 * (density - 0.45)) * (1.0 - 0.18 * weather.y);
    body = (body + direct) * mix(0.55, 1.0, daylight());
    return vec4(mix(body, overcast, smoothstep(0.55, 1.0, weather.x)), cover);
}

vec3 skyColor(vec3 ray) {
    vec3 air = airColor(ray);
    if (ray.y <= 0.0) return air;
    float day = daylight();
    float toward = max(dot(ray, skySun.xyz), 0.0);
    float lunar = max(-dot(ray, skySun.xyz), 0.0);
    vec3 sky = mix(air, zenithLight, 1.0 - exp(-4.0 * ray.y));
    sky += vec3(0.55, 0.16, 0.03) * dusk() * pow(toward, 3.0) * exp(-4.5 * ray.y);
    if (day < 0.5) sky += (1.0 - 2.0 * day) * 0.7 * stars(ray) * smoothstep(0.06, 0.38, ray.y);
    sky += sunLight * day * (0.05 * pow(toward, 24.0) + 0.42 * pow(toward, 420.0));
    sky += sunLight * day * 14.0 * smoothstep(0.99986, 0.99995, toward);
    sky += vec3(0.62, 0.72, 0.86) * (0.05 * pow(lunar, 90.0) + smoothstep(0.99972, 0.99984, lunar));
    vec4 cloud = cloudColor(ray, toward);
    sky = mix(sky, cloud.rgb, cloud.a * smoothstep(0.005, 0.11, ray.y));
    return mix(sky, air, max(weather.z * 0.85, exp(-32.0 * ray.y)));
}
