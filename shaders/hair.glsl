bool hair() {
    return surface == 2 || surface == 8 || surface == 10;
}

// Each tapered strip has a unique integer U tile. Fade fine fibers into coverage at distance.
vec3 lockColor(out float opacity) {
    float index = floor(uv.x);
    float seed = fract(index * 0.618034);
    float across = fract(uv.x);
    vec4 root = textureLod(texture0, secondary, 1.0);
    if (root.a < 0.72) discard;
    float strand = across * (1.4 + 0.8 * seed) + 0.16 * sin(uv.y * 6.0 + index);
    float resolve = 1.0 - smoothstep(0.20, 0.75, fwidth(strand));
    float groove = cos(6.283185 * strand);
    float core = smoothstep(0.0, 0.45, min(across, 1.0 - across));
    float taper = smoothstep(0.0, 0.07, uv.y) * (1.0 - smoothstep(0.5, 1.0, uv.y));
    float fade = 1.0 - smoothstep(2.0, 6.5, distance(position, eye));
    opacity = core * taper * fade * (0.64 + 0.36 * resolve * groove);
    if (opacity < 0.012) discard;
    float value = (dot(root.rgb, vec3(0.25, 0.62, 0.13)) + 0.018) / (detail.w + 0.018);
    return colDiffuse.rgb * (0.40 + 0.46 * seed + 0.27 * min(1.7, value));
}

// A filtered one-dimensional noise field creates fine strands along the atlas guides.
float fiberNoise(float x) {
    float width = fwidth(x);
    vec3 seed = vec3(floor(x), 1.0, 0.5);
    float value = mix(grain(seed), grain(seed + vec3(1,0,0)), smoothstep(0.0, 1.0, fract(x)));
    return (value - 0.5) * (1.0 - smoothstep(0.45, 1.7, width));
}

vec3 hairColor(vec4 texel, out float opacity) {
    if (surface == 2 && texel.a < 0.73) discard;
    if (surface == 8 && texel.a >= 0.73) discard;
    opacity = surface == 2 ? 1.0 : smoothstep(0.02, 0.73, texel.a);
    float strand = dot(texel.rgb, vec3(0.25, 0.62, 0.13));
    vec4 smoothSample = texture(texture0, uv, 1.8);
    float average = dot(smoothSample.rgb, vec3(0.25, 0.62, 0.13));
    float coverage = smoothstep(0.70, 0.998, texel.a);
    // Very pale source maps have baked highlights along the card edges.
    float influence = coverage * (1.0 - 0.88 * smoothstep(0.35, 0.56, detail.w));
    float contrast = influence * (strand - average) / max(0.075, average);
    // Keep the fine texture while letting the scene supply the broad highlights.
    float exposure = (average + 0.018) / (detail.w + 0.018);
    float value = mix(0.88, 0.67 + 0.33 * min(1.65, exposure), influence);
    if (secondary == vec2(0.0)) {
        float curl = tissue(rest * 245.0) + 0.66 * tissue(rest * 632.0);
        return colDiffuse.rgb * (0.63 + 0.22 * value + 0.78 * curl);
    }
    float path = secondary.x + 0.00052 * sin(secondary.y * 103.0 + secondary.x * 139.0);
    float fibers = 0.22 * fiberNoise(path * 460.0) + 0.39 * fiberNoise(path * 1285.0);
    float light = 0.24 + 0.86 * value / (1.0 + value * 0.32);
    return colDiffuse.rgb * light * (1.0 + 0.41 * clamp(contrast, -0.7, 0.55) + fibers);
}

// Two shifted specular lobes follow the combed direction instead of the card normal.
vec3 hairSheen(vec3 base, vec3 n, vec3 v, vec3 l) {
    vec3 h = normalize(v + l);
    vec3 t = normalize(fiber + vec3(0.00001));
    float shift = surface == 10 ? fract(floor(uv.x) * 0.618034) : dot(base, vec3(0.33));
    float primary = dot(normalize(t + n * (0.08 + 0.12 * shift)), h);
    float alternate = dot(normalize(t - 0.26 * n), h);
    float facing = smoothstep(-0.15, 0.85, dot(n, l));
    vec3 sheen = vec3(0.19, 0.17, 0.15) * exp(-48.0 * primary * primary);
    sheen += (0.08 + base * 0.26) * exp(-18.0 * alternate * alternate);
    if (secondary == vec2(0.0)) sheen *= 0.22;
    return sheen * facing * (0.42 + 0.52 * shift);
}
