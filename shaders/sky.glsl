// World-space daylight, distant terrain and water share one horizon colour.
float daylight() {
    return smoothstep(-0.15, 0.21, skySun.y);
}

float dusk() {
    return (1.0 - smoothstep(0.0, 0.58, abs(skySun.y))) * (1.0 - weather.x);
}

vec3 horizonColor() {
    vec3 clear = mix(vec3(0.071, 0.112, 0.186), vec3(0.788, 0.854, 0.898), daylight());
    clear += vec3(0.22, 0.034, -0.105) * dusk();
    vec3 cloud = mix(vec3(0.081, 0.105, 0.137), vec3(0.654, 0.716, 0.748), daylight());
    return mix(clear, cloud, clamp(weather.x * 0.8 + weather.z * 0.42, 0.0, 1.0));
}

float stars(vec3 ray) {
    vec2 p = ray.xz * (255.0 / (0.85 + ray.y));
    vec2 cell = floor(p);
    vec2 jitter = vec2(grain(cell), grain(cell + 71.9));
    float spot = 1.0 - smoothstep(0.006, 0.055, dot(fract(p) - jitter, fract(p) - jitter));
    return spot * smoothstep(0.977, 1.0, grain(cell + 39.2));
}

float cloudField(vec2 p) {
    const mat2 rotate = mat2(1.63, 1.16, -1.16, 1.63);
    float sum = 0.0, weight = 0.53;
    for (int octave = 0; octave < 5; ++octave) {
        sum += weight * variation(p);
        p = rotate * p + 1.53;
        weight *= 0.49;
    }
    return sum;
}

vec3 skyColor(vec3 ray) {
    float day = daylight();
    float altitude = clamp(ray.y, 0.0, 1.0);
    float angle = dot(ray, skySun.xyz);
    float solar = max(0.0, angle);
    float lunar = max(0.0, -angle);
    vec3 horizon = horizonColor();
    vec3 zenith = mix(vec3(0.012, 0.023, 0.072), vec3(0.164, 0.421, 0.704), day);
    vec3 sky = mix(horizon, zenith, smoothstep(0.0, 1.0, sqrt(altitude)));
    sky += vec3(1.0, 0.49, 0.17) * dusk() * pow(solar, 4.0) * (1.0 - altitude) * 0.45;
    if (ray.y <= 0.0) return horizon;
    if (day < 0.5) sky += (1.0 - 2.0 * day) * stars(ray) * smoothstep(0.06, 0.38, altitude);
    vec3 sunlight = mix(vec3(1.0, 0.54, 0.27), vec3(1.0, 0.93, 0.77), smoothstep(0.0, 0.45, skySun.y));
    float flare = 0.12 * pow(solar, 13.0) + 0.32 * pow(solar, 180.0) + 0.37 * pow(solar, 1800.0);
    sky += sunlight * day * (flare + 1.4 * smoothstep(0.99986, 0.99994, solar));
    sky += vec3(0.76, 0.87, 1.0) * (0.16 * pow(lunar, 87.0) + smoothstep(0.99972, 0.99984, lunar));
    vec2 p = ray.xz * (1.55 / (altitude + 0.085)) + eye.xz * 0.0015 + vec2(0.006, 0.002) * time;
    float cloud = cloudField(p);
    float threshold = mix(0.635, 0.15, weather.x);
    float cover = smoothstep(threshold - 0.055, threshold + 0.176, cloud);
    float silver = (1.0 - cover) * pow(solar, 12.0) * 0.9;
    vec3 vapor = mix(vec3(0.07, 0.10, 0.17), vec3(0.97, 0.96, 0.94), day);
    vapor *= 1.0 - weather.x * 0.26 - weather.y * 0.17 - cloud * 0.12;
    vapor += day * sunlight * (silver + dusk() * 0.26);
    vapor *= 1.0 + (cloud - 0.5) * 0.29;
    sky = mix(sky, vapor, cover * smoothstep(0.01, 0.12, altitude));
    return mix(sky, horizon, max(weather.z * 0.81, 1.0 - smoothstep(0.0, 0.055, altitude)));
}

vec3 seaColor(vec3 ray, float dist) {
    vec2 p = position.xz;
    float soft = 1.0 - smoothstep(80.0, 420.0, dist);
    float a = sin(p.y * 1.5 + time * 0.57 + 1.4 * sin(p.x * 0.67));
    float b = sin(p.y * 5.8 - p.x * 2.9 + time * 1.86 + a + sin(p.x * 1.84 - time));
    float ripple = a * 0.46 + b * 0.54;
    float facing = pow(1.0 - abs(ray.y), 4.0);
    vec3 water = mix(vec3(0.07, 0.36, 0.38), vec3(0.16, 0.36, 0.50), smoothstep(0.0, 100.0, dist));
    water *= (0.18 + 0.82 * daylight()) * (1.0 - weather.x * 0.24);
    water = mix(water, horizonColor(), 0.49 * facing);
    vec3 reflected = normalize(vec3(ray.x, -ray.y + ripple * 0.16, ray.z));
    float glint = pow(max(dot(reflected, sun), 0.0), 145.0) * (1.0 - weather.x);
    water += mix(vec3(0.24, 0.31, 0.42), vec3(0.95, 0.72, 0.44), daylight()) * glint;
    return water + soft * ripple * vec3(0.026, 0.044, 0.054) * (0.24 + 0.76 * daylight());
}
