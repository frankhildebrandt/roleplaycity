// The palette holds display values. Light adds up in linear space and is encoded once at the end.
vec3 linear(vec3 color) {
    return color * (color * (color * 0.305306011 + 0.682171111) + 0.012522878);
}

const float exposure = 1.08;

// Film never clips. Follow the brightest channel to keep the hue and let strong light fade a little to white.
// The square root doubles as the display curve.
vec3 display(vec3 light) {
    vec3 x = light * exposure;
    float peak = max(max(x.r, x.g), max(x.b, 0.0001));
    return sqrt(mix(x * ((1.0 - exp(-peak)) / peak), 1.0 - exp(-x), 0.4));
}

// Recover the light from an image that already went through display().
vec3 undisplay(vec3 color) {
    return -log(1.0 - min(color * color, 0.99)) / exposure;
}

float daylight() {
    return smoothstep(-0.15, 0.21, skySun.y);
}

float dusk() {
    return (1.0 - smoothstep(0.0, 0.46, abs(skySun.y))) * (1.0 - weather.x);
}

// On its long way through the air near the horizon sunlight loses blue first. The moon takes over at night.
vec3 sunColor() {
    float height = max(skySun.y, 0.0);
    float path = 1.0 / (height + 0.025 * exp(-11.0 * height)) - 1.0;
    vec3 day = vec3(3.0, 2.86, 2.62) * exp(-path * vec3(0.040, 0.088, 0.185));
    vec3 key = day * smoothstep(0.0, 0.075, skySun.y) + vec3(0.054, 0.083, 0.142) * smoothstep(0.0, 0.14, -skySun.y);
    return key * (1.0 - 0.95 * weather.x) * (1.0 - 0.75 * weather.z);
}

// Light of the whole sky on a level surface. A closed cloud cover glows evenly and takes the colour out.
vec3 domeColor() {
    float day = daylight();
    vec3 clear = mix(vec3(0.028, 0.044, 0.094), vec3(0.45, 0.53, 0.66), day) + vec3(0.105, 0.030, 0.012) * dusk();
    vec3 cover = mix(vec3(0.045, 0.056, 0.080), vec3(0.72, 0.76, 0.82), day);
    return mix(clear, cover, max(weather.x, 0.7 * weather.z)) * (1.0 - 0.22 * weather.y);
}

// Distant terrain, water and the lower sky meet in one colour.
vec3 horizonColor() {
    float day = daylight();
    vec3 clear = mix(vec3(0.0065, 0.0120, 0.0290), vec3(0.58, 0.92, 1.28), day) + vec3(0.42, 0.10, -0.16) * dusk() * day;
    vec3 cover = mix(vec3(0.0080, 0.0110, 0.0170), vec3(0.57, 0.63, 0.68), day);
    return mix(clear, cover, clamp(weather.x * 0.85 + weather.z * 0.5, 0.0, 1.0)) * (1.0 - 0.25 * weather.y);
}

vec3 zenithColor() {
    vec3 clear = mix(vec3(0.0016, 0.0032, 0.0115), vec3(0.030, 0.215, 0.740), daylight());
    return mix(clear, 0.9 * horizonColor(), max(smoothstep(0.35, 1.0, weather.x), 0.8 * weather.z));
}
