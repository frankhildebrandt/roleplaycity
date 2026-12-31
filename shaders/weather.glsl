// How wet open ground is. In the cold only lanes with salt on them are, all the time.
float moisture(float salted) {
    return snow > 0.0 ? mix(weather.w, max(0.55 * salted, 0.5 * weather.w), cold()) : weather.w;
}

// Snowflakes, soft discs that take the light of the whole sky.
vec4 flakeColor(float dist, float density) {
    float cover = smoothstep(0.5, 1.2, dist) * (1.0 - smoothstep(10.0, 17.0, dist));
    float alpha = 0.9 * cover * density * smoothstep(1.0, 0.35, length(uv));
    return developed(display(1.25 * domeLight + 0.22 * sunLight + 0.015), alpha, airLight);
}

vec4 rainColor() {
    float dist = length(offset);
    float fade = smoothstep(0.8, 2.4, dist) * (1.0 - smoothstep(7.0, 14.0, dist));
    float density = smoothstep(secondary.y * 0.74, secondary.y * 0.74 + 0.26, weather.y);
    if (flaky(secondary.y)) return flakeColor(dist, density);
    float alpha = (1.0 - uv.y * 0.84) * fade * density * (0.18 + secondary.x * 0.24);
    alpha *= 1.0 + storm.w * (1.7 * gust(gustPhase(position.xz, time), time) - 0.6);
    return developed(display(1.5 * domeLight + 0.02), alpha, airLight);
}

// Rings spread from drops that hit standing water. Every cell repeats its drop at another place.
vec2 rings(float scale, float seed) {
    vec2 p = ground(scale);
    // Recover the absolute cell index without losing the sub-cell position at a boundary.
    vec2 cell = round(position.xz * scale - fract(p));
    float phase = time * 1.15 + grain(cell + seed);
    float age = fract(phase);
    vec2 drop = vec2(grain(cell + floor(phase) * 7.1 + seed), grain(cell - floor(phase) * 3.7 + seed));
    vec2 from = fract(p) - 0.25 - 0.5 * drop;
    float dist = max(length(from), 0.001);
    float wave = dist - 0.42 * age;
    return from / dist * sin(wave * 62.0) * exp(-240.0 * wave * wave) * (1.0 - age) * (1.0 - age);
}

#include "puddles.glsl"

// Shelter and snow already reduce soak. Rain reaches the gaps between the
// highest waves, while washBeach alone wets the lower half of the surf.
vec3 wetGround(vec3 color, inout vec3 n, inout float film, float soak, float dist, float path) {
    if (tagged(0x10) && secondary.y < -2.0) {
        float exposure = clamp(secondary.x, 0.0, 1.0) * smoothstep(8.0, 10.0, uv.x);
        float top = surfTop(weather, exposure) * (1.0 - smoothstep(90.0, 170.0, dist));
        float above = smoothstep(0.5 * top, max(top, 0.01), position.y - secondary.y);
        float shore = smoothstep(6.0, 8.0, uv.x) * (1.0 - smoothstep(-2.5, -2.0, secondary.y));
        soak *= mix(1.0, above, shore);
    }
    if (soak <= 0.0) return color;

    float pixel = max(length(stepX.xz), length(stepY.xz));
    WetPatch wet = wetPatch(color, soak, pixel, path);
    film = wet.film;
    if (wet.pool > 0.0) {
        vec2 slope = vec2(0.0);
        float falling = weather.y * (1.0 - smoothstep(9.0, 22.0, dist)) * (1.0 - smoothstep(0.006, 0.022, pixel));
        if (falling > 0.0)
            slope = (rings(3.1, 0.0) + rings(4.3, 19.0)) * (0.075 * falling * wet.pool);
        n = normalize(mix(n, vec3(0.0, 1.0, 0.0), 0.96 * wet.pool) + vec3(slope.x, 0.0, slope.y));
    }
    return color * (1.0 - wet.darkening);
}
