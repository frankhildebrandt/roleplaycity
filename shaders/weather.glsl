float hazeAt(float distanceToEye) {
    float fog = weather.z;
    float reach = fogDistance > 0.0 ? fogDistance : 3140.0;
    float density = 0.00042 * (3140.0 / reach) + 0.00155 * weather.y + 0.021 * fog * fog * fog;
    float low = exp(-0.006 * max(0.0, min(position.y, eye.y)));
    density *= mix(1.0, max(0.42, low), fog);
    float fade = 1.0 - exp(-max(0.0, distanceToEye - 3.0) * density);
    return mix(fade, 1.0, smoothstep(0.46 * reach, reach, distanceToEye));
}

vec4 rainColor() {
    float dist = length(position - eye);
    float fade = smoothstep(0.8, 2.4, dist) * (1.0 - smoothstep(7.0, 14.0, dist));
    float density = smoothstep(secondary.y * 0.74, secondary.y * 0.74 + 0.26, weather.y);
    float alpha = (1.0 - uv.y * 0.84) * fade * density * (0.18 + secondary.x * 0.24);
    return vec4(mix(vec3(0.45, 0.58, 0.71), vec3(0.85, 0.91, 0.97), daylight()), alpha);
}

vec3 streetMaterial(vec3 color, float dist) {
    float close = 1.0 - smoothstep(18.0, 60.0, dist);
    vec2 p = position.xz;
    float graininess = (grain(floor(p * 61.0)) - 0.5) * close;
    float stone = variation(p * 2.15) - 0.5;
    float broad = variation(p * 0.33) - 0.5;
    if (color.r < 0.6) {
        float track = abs(abs(mod(p.y + 11.5, 48.0) - 24.0) - 1.56);
        float wheel = smoothstep(0.10, 0.44, abs(track - 0.76));
        return color * (0.91 + 0.20 * broad + 0.19 * graininess + 0.1 * stone + 0.08 * wheel);
    }
    float slab = grain(floor(p * vec2(0.5, 1.0))) - 0.5;
    return color * (0.97 + 0.074 * broad + 0.07 * slab + 0.075 * graininess + 0.039 * stone);
}

// Only terrain and explicitly tagged quay paving receive the wet layer.
vec3 wetGround(vec3 rgb, vec3 n, vec3 v, float dist, float visible) {
    if (weather.w <= 0.005 || surface != 0 || n.y < 0.72) return rgb;
    bool terrain = tint.a > 0.06 && tint.a < 0.065;
    bool quay = tint.a > 0.077 && tint.a < 0.08;
    if (!(terrain || quay)) return rgb;
    float road = terrain ? (1.0 - smoothstep(0.0, 0.46, uv.x)) * smoothstep(-1.85, -1.23, secondary.y) : 1.0;
    float paving = terrain && tint.r > 0.69 && tint.g > 0.62 && tint.b > 0.64 ? 1.0 : 0.0;
    float damp = max(road, paving) * weather.w;
    rgb *= 1.0 - weather.w * 0.105 - damp * 0.19;
    if (damp < 0.01 || dist > 145.0) return rgb;
    vec2 p = position.xz;
    float pool = variation(p * 0.54) * 0.76 + variation(p * 2.1) * 0.24;
    float film = smoothstep(0.41, 0.74, pool);
    float ripple = sin(p.x * 22.0 + time * 6.0) * sin(p.y * 27.0 + time * 9.0);
    vec3 surfaceNormal = normalize(n + vec3(0.007, 0.0, 0.019) * ripple * weather.y);
    vec3 direction = reflect(-v, surfaceNormal);
    float facing = pow(1.0 - clamp(dot(v, n), 0.0, 1.0), 3.0);
    float glint = pow(max(dot(direction, sun), 0.0), 110.0) * (1.0 - weather.x) * visible;
    float fade = damp * (1.0 - smoothstep(70.0, 145.0, dist));
    vec3 sky = horizonColor() * (0.54 + 0.22 * visible);
    float gloss = (0.11 + 0.53 * facing) * (0.36 + 0.64 * film);
    float level = 1.0 - smoothstep(0.06, 0.30, abs(position.y - reflectionPlane.x));
    if (reflectionPlane.y > 0.0 && level > 0.0) {
        vec2 st = screen.xy / screen.z * vec2(0.5, -0.5) + 0.5;
        float rippleSize = (0.006 + 0.015 * (1.0 - film)) * weather.y;
        st.y += rippleSize * (ripple + 0.5 * (grain(floor(p * 65.0)) - 0.5));
        vec2 blur = vec2(0.002, 0.008) * (1.2 - film);
        vec3 image = 0.5 * texture(reflectionMap, st).rgb;
        image += 0.25 * (texture(reflectionMap, st - blur).rgb + texture(reflectionMap, st + blur).rgb);
        float range = 1.0 - smoothstep(32.0, 60.0, dist);
        sky = mix(sky, image, range * level * smoothstep(0.14, 0.52, damp));
    }
    return mix(rgb, sky, fade * gloss) + vec3(1.0, 0.85, 0.65) * fade * glint;
}
