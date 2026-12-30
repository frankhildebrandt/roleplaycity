#include "tone.glsl"
#include "flakes.glsl"

// A pass either collects light for the film or writes display values right away.
vec3 exposed(vec3 light) {
    return linearTarget > 0.0 ? light : display(light);
}

// Colour and cover of materials that work with display values, such as skin and hair.
// The air at the horizon stands for whatever a strand or a drop is seen against.
vec4 developed(vec3 shown, float cover, vec3 air) {
    if (linearTarget == 0.0) return vec4(shown, cover);
    if (cover < 1.0) cover = lightCover(shown, cover, luma(display(0.6 * air)));
    // White cloth in the sun is close to the end of the film. It must not count as a lamp.
    return vec4(min(undisplay(shown), vec3(3.0)), cover);
}

float daylight() {
    return smoothstep(-0.15, 0.21, skySun.y);
}

// Warm light around sunrise and sunset. It fades soon after the sun has left the sky.
float dusk() {
    return (1.0 - smoothstep(0.0, skySun.y > 0.0 ? 0.46 : 0.17, abs(skySun.y))) * (1.0 - weather.x);
}

// Light from below on clouds. The sun still reaches them after it has set for the ground.
float late() {
    return smoothstep(-0.21, -0.04, skySun.y) * (1.0 - smoothstep(0.03, 0.26, skySun.y)) * (1.0 - weather.x);
}

// The blue hour. The sun is below the horizon and still lights the upper air.
float twilight() {
    return (1.0 - smoothstep(-0.10, 0.10, skySun.y)) * smoothstep(-0.38, -0.08, skySun.y) * (1.0 - weather.z);
}

// On its long way through the air near the horizon sunlight loses blue first, and more of it on hazy days.
vec3 throughAir(float height) {
    float path = 1.0 / (height + 0.025 * exp(-11.0 * height)) - 1.0;
    return vec3(3.0, 2.86, 2.62) * exp(-path * (1.0 + 0.45 * duskGlow.a) * vec3(0.040, 0.088, 0.185));
}

// Share of the night that has come. It starts after the sun has lost its light.
float nightfall() {
    return smoothstep(0.02, 0.30, -skySun.y);
}

// Light of the moon as a share of a night with a full one high in the sky.
float moonlight() {
    return nightfall() * moon.w;
}

// The brighter of sun and moon. The moon takes over at night, bright enough under a clear sky for shadows on the ground.
vec3 sunColor() {
    vec3 key = throughAir(max(skySun.y, 0.0)) * smoothstep(0.0, 0.075, skySun.y)
             + vec3(0.150, 0.222, 0.345) * moonlight();
    return key * (1.0 - 0.95 * weather.x) * (1.0 - 0.75 * weather.z);
}

// Lightning brightens everything below the sky for a moment.
vec3 flashLight() {
    return vec3(0.42, 0.50, 0.72) * storm.z;
}

// The towering clouds of a thunderstorm swallow half of the day.
float gloom() {
    return 1.0 - 0.45 * thunder;
}

// Light of the whole sky on a level surface. A closed cloud cover glows evenly and takes the colour out. Without a moon
// the eye finds its way by the stars, so nobody walks in the dark.
vec3 domeColor() {
    float day = daylight();
    vec3 clear = mix(vec3(0.028, 0.044, 0.094), vec3(0.45, 0.53, 0.66), day)
               + (0.19 * duskGlow.rgb + vec3(0.0, 0.0, 0.006)) * dusk()
               + vec3(0.050, 0.092, 0.205) * twilight() + 0.20 * afterglow.rgb * late()
               + vec3(0.050, 0.072, 0.112) * (nightfall() - moonlight());
    vec3 cover = mix(vec3(0.045, 0.056, 0.080), vec3(0.72, 0.76, 0.82), day);
    return mix(clear, cover, max(weather.x, 0.7 * weather.z)) * (1.0 - 0.22 * weather.y * (1.0 - cold())) * gloom() + flashLight();
}

// Closed cloud or fog seen from the side.
vec3 greyColor() {
    return mix(vec3(0.0080, 0.0110, 0.0170), vec3(0.57, 0.63, 0.68), daylight());
}

// Distant terrain, water and the lower sky meet in one colour.
vec3 horizonColor() {
    float day = daylight();
    vec3 noon = mix(vec3(0.58, 0.92, 1.28), vec3(0.96, 1.00, 1.03), 0.5 * duskGlow.a);
    vec3 clear = mix(vec3(0.0065, 0.0120, 0.0290), noon, day)
               + (0.76 * duskGlow.rgb - vec3(0.0, 0.02, 0.18)) * dusk() * day
               + vec3(0.095, 0.135, 0.235) * twilight();
    return mix(clear, greyColor(), clamp(weather.x * 0.85 + weather.z * 0.5, 0.0, 1.0)) * (1.0 - 0.25 * weather.y) * gloom();
}

vec3 zenithColor() {
    vec3 noon = mix(vec3(0.030, 0.215, 0.740), vec3(0.120, 0.330, 0.750), 0.6 * duskGlow.a);
    vec3 clear = mix(vec3(0.0016, 0.0032, 0.0115), max(noon, 0.0), daylight())
               + vec3(0.012, 0.034, 0.120) * twilight();
    return mix(clear, 0.9 * horizonColor(), max(smoothstep(0.35, 1.0, weather.x), 0.8 * weather.z));
}
