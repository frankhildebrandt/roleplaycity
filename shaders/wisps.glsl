// What makes one evening differ from the next: the colours of the sky away from the sun and veils of ice far above the
// other clouds. Their light and cover come from games/linden/environment/mood.lua.

// After sunset a purple light stands above the place of the sun, and opposite a pink belt rises over the shadow of the
// earth.
vec3 lateSky(vec3 ray) {
    float west = 0.5 + 0.5 * dot(normalize(ray.xz + 0.0001), normalize(skySun.xz + 0.0001)), east = 1.0 - west;
    float belt = (ray.y - 0.11 - 0.9 * max(-skySun.y, 0.0)) / 0.075, purple = (ray.y - 0.27) / 0.19;
    return lateLight * (0.60 * east * east * exp(-belt * belt) + 0.75 * west * west * west * exp(-purple * purple));
}

// Long streaks along the wind, broken into small flakes where the air is restless. They come in broad fields.
float wispAt(vec2 p) {
    float field = textureLod(noiseMap, p * 0.033 + 0.27, 0.0).r;
    vec2 along = vec2(0.86 * p.x + 0.51 * p.y, 0.86 * p.y - 0.51 * p.x) + 0.9 * (field - 0.5);
    float streaks = 0.62 * textureLod(noiseMap, along * vec2(0.035, 0.21), 0.0).a +
                    0.38 * textureLod(noiseMap, along * vec2(0.11, 0.83) + 0.4, 0.0).a;
    float flakes = 0.72 * textureLod(noiseMap, along * vec2(0.30, 0.44), 0.0).a +
                   0.36 * textureLod(noiseMap, along * vec2(0.66, 0.92) + 0.7, 1.0).a - 0.02;
    return mix(streaks, flakes, ripples) + 0.55 * (field - 0.5);
}

// The sun reaches this height longer than the ground, so the colours run from white over gold to red.
vec3 behindWisps(vec3 sky, vec3 ray, float toward) {
    float edge = mix(0.74, 0.36, afterglow.a), soft = mix(0.30, 0.40, ripples);
    float cover = smoothstep(edge, edge + soft, wispAt(ray.xz / (ray.y + 0.07) + 0.3 * cloudDrift(eye.xz, time)));
    cover *= 0.8 * smoothstep(0.02, 0.16, ray.y);
    float above = max(skySun.y + 0.07, 0.0);
    vec3 direct = throughAir(above) * smoothstep(0.0, 0.10, above) * (0.24 + 0.5 * pow(toward, 8.0));
    vec3 light = direct + 0.75 * cloudDome() + lateLight * (0.9 + 0.9 * toward * toward);
    return mix(sky, light, cover);
}
