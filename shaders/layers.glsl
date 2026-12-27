// Distances are in metres in the bind pose, so the weave follows the moving cloth.
float layerLine(float d, float halfWidth) {
    float pixel = max(0.00005, 0.6 * fwidth(d));
    return 1.0 - smoothstep(halfWidth - pixel, halfWidth + pixel, abs(d));
}

float layerRib(float distance, float period) {
    float fade = 1.0 - smoothstep(0.32, 0.95, fwidth(distance) / period);
    return cos(distance * (6.2831853 / period)) * fade;
}

vec3 shortsColor(vec3 cloth) {
    float waist = uv.x;
    float hem = uv.y;
    if (detail.w == 3.0) {
        float stripe = smoothstep(-0.15, 0.20, layerRib(hem, 0.036));
        cloth = mix(cloth, vec3(0.78, 0.81, 0.82), stripe);
    }
    vec3 elastic = colDiffuse.rgb * 0.68;
    float tape = max(smoothstep(-0.001, 0.001, waist), 1.0 - smoothstep(-0.002, 0.0, hem));
    cloth = mix(cloth, elastic, tape);
    float seam = layerLine(hem - 0.003, 0.0008) + layerLine(waist + 0.003, 0.0008);
    cloth *= 1.0 - 0.23 * seam;
    if (detail.w != 5.0) {
        float trim = layerLine(waist - 0.024, 0.002) + layerLine(waist - 0.017, 0.0008);
        cloth = mix(cloth, vec3(0.85, 0.82, 0.73), 0.77 * trim);
    }
    return cloth;
}

vec3 sockColor(vec3 cloth) {
    float band = smoothstep(-0.001, 0.002, uv.y);
    cloth *= 1.0 - 0.14 * band + 0.08 * band * layerRib(rest.x + rest.z, 0.004);
    if (detail.w == 8.0) {
        float trim = layerLine(uv.y + 0.013, 0.005) + layerLine(uv.y + 0.030, 0.005);
        cloth = mix(cloth, vec3(0.86, 0.84, 0.75), trim);
    }
    float toe = 1.0 - smoothstep(-0.020, -0.016, uv.x);
    return cloth * (1.0 - 0.19 * toe - 0.21 * layerLine(uv.x + 0.019, 0.001));
}

vec3 gloveColor(vec3 cloth, float grain) {
    float cuff = 1.0 - smoothstep(-0.032, -0.030, uv.y);
    cloth *= 1.0 - 0.23 * cuff - 0.22 * layerLine(uv.y + 0.025, 0.0014);
    if (detail.w == 11.0) {
        float rib = layerRib(uv.x + 0.45 * abs(rest.z), 0.003);
        return cloth * (1.0 + 0.15 * rib + 0.26 * grain);
    }
    float grazing = 1.0 - abs(dot(normalize(normal), normalize(eye - position)));
    return cloth + vec3(0.11, 0.12, 0.13) * grazing * grazing;
}

// The shoe mask follows the UV islands so heels and tread keep their dark rubber.
vec3 layerColor() {
    if (pass == 1) return vec3(1.0);
    if (detail.w >= 12.0) {
        vec3 leather = texture(texture0, uv).rgb;
        if (detail.w == 12.0 || secondary.x > 0.5) return leather;
        float light = dot(leather, vec3(0.23, 0.63, 0.14));
        return colDiffuse.rgb * (0.50 + 0.42 * sqrt(min(1.9, light * 34.0)));
    }
    float close = 1.0 - smoothstep(0.001, 0.004, length(fwidth(rest)));
    float fiber = close > 0.0 ? tissue(rest * 770.0) * close : 0.0;
    vec3 cloth = colDiffuse.rgb * (1.0 + 0.17 * fiber);
    if (detail.w <= 5.0) return shortsColor(cloth);
    if (detail.w <= 8.0) return sockColor(cloth);
    return gloveColor(cloth, fiber);
}
