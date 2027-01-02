// The signed sight range selects the medium without changing the layout of the shared frame.
bool submerged() {
    return fogDistance < 0.0;
}

// The showers and fog banks in front of what is drawn: their share of the air and their light.
float veil = 0.0;
vec3 veilLight = vec3(0.0);

#include "rainbow.glsl"

// Clouds and damp air shine all around the lightning.
vec3 flashGlow(vec3 ray) {
    if (storm.z <= 0.0) return vec3(0.0);
    vec3 strike = normalize(vec3(storm.x - eye.x, 420.0, storm.y - eye.z));
    float toward = max(dot(ray, strike), 0.0);
    return flashLight() * (0.30 + 0.45 * toward * toward + 1.6 * pow(toward, 14.0));
}

// The band above a sun that sets: red all along the horizon, yellow close to the sun.
vec3 embers(float toward) {
    return emberLight * (0.9 * pow(toward, 3.0) + 1.5 * pow(toward, 14.0) * vec3(1.0, 1.45, 0.8));
}

// Haze glows toward the sun. The sky uses the same colour at the horizon, so hills dissolve into it.
vec3 airColor(vec3 ray) {
    if (submerged()) {
        float sky = smoothstep(-0.75, 0.95, ray.y);
        float light = mix(0.095, 1.0, daylight()) * (1.0 - 0.36 * weather.y);
        float depth = max(0.0, -eye.y - 3.0);
        return mix(vec3(0.008, 0.068, 0.11), vec3(0.033, 0.32, 0.35), sky) * light * exp(-0.078 * depth);
    }
    float toward = max(dot(ray, skySun.xyz), 0.0);
    float glow = 0.055 * pow(toward, 5.0) + 0.13 * pow(toward, 40.0);
    vec3 low = sunLight * glow * daylight() + embers(toward);
    return mix(airLight + low, veilLight, veil) + flashGlow(ray);
}

// Share of light that a metre of heavy rain scatters. Snowflakes hide much more.
float curtainDensity() {
    return mix(0.00155, 0.0062, cold());
}

// Share of light that a metre of air close to the ground scatters in this weather.
float airDensity(vec4 sky) {
    float reach = fogDistance > 0.0 ? fogDistance : 3140.0;
    float damp = 0.00002 + 0.00018 * sky.x * sky.x;
    return (0.00036 * (3140.0 / reach) + damp) * (1.0 + 0.7 * duskGlow.a) + curtainDensity() * sky.y + 0.021 * sky.z * sky.z * sky.z;
}

// Look through the showers and fog banks on the way. Curtains of rain are darker than fog and snow, and both stand out most from
// the clear air outside. A rainbow stands in the rain. Return how thick they are.
float veilAlong(vec3 ray, float distanceToEye) {
    if (frontCount == 0) return 0.0;
    vec2 thick = crossedFronts(ray, distanceToEye) * mix(vec2(0.0034, 0.006), vec2(curtainDensity(), 0.021), weatherHere.yz);
    float sum = thick.x + thick.y;
    if (sum < 0.0001) return 0.0;
    veilLight = greyColor() * (mix(mix(0.46, 0.75, weatherHere.y), 1.0, cold()) * thick.x + mix(1.45, 1.10, weatherHere.z) * thick.y) / sum;
    veilLight += rainbowLight(ray, thick.x) * thick.x / sum;
    veil = 1.0 - exp(-sum);
    return sum;
}

// Share of the view that the air covers. Blue scatters first, fog hides all colours alike. The colour of the air
// between the eye and this point is in airColor() from then on.
vec3 hazeAt(float distanceToEye) {
    if (submerged()) {
        float d = distanceToEye / -fogDistance;
        vec3 transmission = exp(-vec3(3.9, 1.5, 1.18) * d);
        return 1.0 - transmission * (1.0 - smoothstep(0.38, 1.0, d));
    }
    float fog = baseWeather.z;
    float reach = fogDistance > 0.0 ? fogDistance : 3140.0;
    float density = airDensity(baseWeather);
    // Estimate the path through the low mist, including rays descending from a lookout.
    vec2 ends = max(vec2(position.y, eye.y), vec2(0.0));
    vec2 low = exp(-0.006 * ends);
    float layer = (low.x + low.y + 4.0 * sqrt(low.x * low.y)) / 6.0;
    density *= mix(1.0, max(0.42, layer), fog);
    vec3 scatter = mix(vec3(0.72, 1.0, 1.42), vec3(1.0), clamp(fog + baseWeather.y, 0.0, 1.0));
    float way = max(0.0, distanceToEye - 3.0);
    float curtain = veilAlong(normalize(position - eye), way);
    veil = max(veil, curtain / (curtain + way * density + 0.0001));
    vec3 fade = 1.0 - exp(-way * density * scatter - curtain);
    return mix(fade, vec3(1.0), smoothstep(0.46 * reach, reach, distanceToEye));
}
