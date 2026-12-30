bool hair() {
    return surface == 2 || surface == 8 || surface == 19;
}

// A filtered one-dimensional noise field creates fine strands along the atlas guides.
float fiberNoise(float x) {
    float width = fwidth(x);
    vec3 seed = vec3(floor(x), 1.0, 0.5);
    float value = mix(grain(seed), grain(seed + vec3(1,0,0)), smoothstep(0.0, 1.0, fract(x)));
    return (value - 0.5) * (1.0 - smoothstep(0.45, 1.7, width));
}

// Blend into the second dye along the length of the cut. Deeper layers and single strands turn earlier.
vec3 hairDye(float path) {
    int length = int(detail.w);
    if (length == 0) return colDiffuse.rgb;
    float crown = length < 128 ? 1.71 : 1.82;
    float along = (crown - rest.y) / (0.01 * float(length & 127));
    along += 0.16 * (1.0 - tint.a) + 0.13 * fiberNoise(path * 95.0) + 0.09 * fiberNoise(path * 390.0);
    return mix(colDiffuse.rgb, detail.rgb, smoothstep(0.44, 0.84, along));
}

vec3 hairColor(vec4 texel, out float opacity) {
    if (surface == 2 && texel.a < 0.73) discard;
    if (surface == 8 && texel.a >= 0.73) discard;
    opacity = surface == 2 ? 1.0 : smoothstep(0.02, 0.73, texel.a);
    float strand = dot(texel.rgb, vec3(0.25, 0.62, 0.13));
    vec4 smoothSample = texture(texture0, uv, 1.8);
    float average = dot(smoothSample.rgb, vec3(0.25, 0.62, 0.13));
    float coverage = smoothstep(0.70, 0.998, texel.a);
    float contrast = coverage * (strand - average) / max(0.075, average);
    // Keep the fine texture while letting the scene supply the broad highlights.
    float exposure = (average + 0.018) / (fract(detail.w) + 0.018);
    float value = mix(0.88, 0.67 + 0.33 * min(1.65, exposure), coverage);
    if (secondary == vec2(0.0)) {
        float curl = tissue(rest * 245.0) + 0.66 * tissue(rest * 632.0);
        return hairDye(0.0) * (0.63 + 0.22 * value + 0.78 * curl);
    }
    float path = secondary.x + 0.00022 * sin(secondary.y * 103.0 + secondary.x * 139.0);
    float fibers = 0.22 * fiberNoise(path * 460.0) + 0.39 * fiberNoise(path * 1285.0);
    float light = 0.24 + 0.86 * value / (1.0 + value * 0.32);
    return hairDye(secondary.x) * light * (1.0 + 0.36 * clamp(contrast, -0.55, 0.55) + fibers);
}

// Each tuft of body hair holds five single hairs that part towards their tips. Below the size of a pixel they fade to their mean coverage.
vec3 tuftColor(out float opacity) {
    float id = floor(uv.y), along = min(fract(uv.y) / 0.98, 1.0);
    float pixel = max(fwidth(uv.x), 0.00001), clear = 1.0, light = 0.0, sum = 0.0;
    for (int i = 0; i < 5; ++i) {
        // Three uneven steps are cheaper than a hash for every pixel and hair.
        vec3 dice = fract((id * 5.0 + float(i) + 1.0) * vec3(0.7548777, 0.5698403, 0.4142136));
        float a = dice.x, b = dice.y, c = dice.z;
        float middle = ((float(i) - 2.0) * 0.36 + (a - 0.5) * 0.30) * (0.62 + 0.38 * along);
        middle += (0.05 + 0.24 * detail.w) * sqrt(along) * sin(along * (3.0 + 9.0 * b) + 6.28 * a);
        float width = 0.062 * sqrt(max(0.0, 1.0 - along / (0.45 + 0.55 * c))) * smoothstep(-0.10, 0.14, along - 0.42 * b);
        float cover = clamp((width - abs(uv.x - middle)) / pixel + 0.5, 0.0, 1.0) * min(1.0, 2.0 * width / pixel);
        clear *= 1.0 - cover;
        light += cover * (0.80 + 0.40 * b);
        sum += cover;
    }
    opacity = 1.0 - clear;
    // Beyond this distance the avatar draws no body hair at all.
    if (pass == 0) opacity *= 1.0 - smoothstep(11.0, 14.0, length(offset));
    if (opacity < 0.01) discard;
    return tint.rgb * (0.66 + 0.34 * along) * light / max(sum, 0.0001);
}

float hairDepth = 1.0;

// The strand direction of a vertex is shorter at roots and in lower layers. The inside of a cut catches
// light from the viewer's side, but less of it.
void shadeHair(inout vec3 base, inout vec3 n, vec3 v) {
    float facing = dot(n, v);
    hairDepth = tint.a * mix(0.50, 1.0, smoothstep(-0.42, 0.02, facing));
    base *= hairDepth;
    n -= 2.0 * min(0.0, facing) * v;
}

// Two shifted specular lobes follow the combed direction instead of the card normal.
vec3 hairSheen(vec3 base, vec3 n, vec3 v, vec3 l) {
    vec3 h = normalize(v + l);
    vec3 t = normalize(fiber + vec3(0.00001));
    float shift = dot(base, vec3(0.33));
    float primary = dot(normalize(t + n * (0.08 + 0.12 * shift)), h);
    float alternate = dot(normalize(t - 0.26 * n), h);
    float facing = smoothstep(-0.15, 0.85, dot(n, l));
    vec3 sheen = vec3(0.30, 0.27, 0.24) * exp(-56.0 * primary * primary);
    sheen += (0.06 + base * 0.62) * exp(-16.0 * alternate * alternate);
    // Single hairs on the skin catch far less light than a combed layer.
    if (secondary == vec2(0.0) || surface == 19) sheen *= 0.22;
    return sheen * facing * (0.42 + 0.52 * shift) * hairDepth;
}
