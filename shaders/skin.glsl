// Sample in bind space. Pores and pigment stay fixed when the head turns or the jaw moves.
float grain(vec3 p) {
    p = fract(p * vec3(0.1031, 0.1030, 0.0973));
    p += dot(p, p.yzx + 33.33);
    return fract((p.x + p.y) * p.z);
}

float tissue(vec3 p) {
    vec3 i = floor(p);
    vec3 f = smoothstep(0.0, 1.0, fract(p));
    vec4 a = vec4(grain(i), grain(i + vec3(1,0,0)), grain(i + vec3(0,1,0)), grain(i + vec3(1,1,0)));
    i.z += 1.0;
    vec4 b = vec4(grain(i), grain(i + vec3(1,0,0)), grain(i + vec3(0,1,0)), grain(i + vec3(1,1,0)));
    vec4 z = mix(a, b, f.z);
    return mix(mix(z.x, z.y, f.x), mix(z.z, z.w, f.x), f.y) - 0.5;
}

float beard() {
    if (detail.w == 0.0) return 0.0;
    return detail.w == 2.0 ? tint.g : max(tint.r, tint.g);
}

vec3 stubble(vec3 skin, float density) {
    vec2 p = uv * vec2(895.0, 660.0);
    float footprint = length(fwidth(p));
    float fade = 1.0 - smoothstep(0.26, 1.18, footprint);
    vec2 cell = floor(p);
    float seed = grain(vec3(cell, 0.0));
    vec2 offset = vec2(grain(vec3(cell, 1.0)), grain(vec3(cell, 2.0))) - 0.5;
    vec2 q = fract(p) - 0.5 - offset * vec2(0.62, 0.46);
    q.x += (seed - 0.5) * q.y;
    float width = 0.11 + 0.16 * footprint;
    float hair = 1.0 - smoothstep(0.12 - width, 0.12 + width, length(q * vec2(1.0, 0.55)));
    float alpha = detail.w == 1.0 ? 0.24 : 0.78;
    float coverage = alpha + fade * ((hair - 0.10) * 0.59 + (seed - 0.5) * 0.11);
    vec3 tone = detail.rgb * (0.78 + (seed - 0.5) * 0.62 * fade);
    return mix(skin, tone, clamp(coverage * density, 0.0, 1.0));
}

vec3 skinColor(vec3 base) {
    float area = length(fwidth(rest));
    float freckles = 1.0 - smoothstep(0.0015, 0.005, area);
    float flush = tint.b;
    if (freckles > 0.0) {
        float patches = tissue(rest * 143.0);
        float flecks = tissue(rest * 610.0);
        flush += freckles * (patches * 0.50 + flecks * 0.26);
        base *= 1.0 - freckles * (0.046 * flecks + 0.075 * tint.b * smoothstep(0.26, 0.45, flecks));
    }
    base *= 1.0 + vec3(0.039, -0.066, -0.062) * flush;
    base *= 1.0 + vec3(0.035, -0.065, -0.035) * secondary.y;
    if (detail.w > 0.0) base = stubble(base, beard());
    return base;
}

// Keep detail in bright faces under overlapping lights without clipping the red channel.
vec3 skinHighlights(vec3 color) {
    float peak = max(color.r, max(color.g, color.b));
    float excess = max(0.0, peak - 0.79);
    return color * (1.0 - excess * excess / ((0.21 + excess) * max(peak, 0.79)));
}

// Sample once per pixel, even when several lights illuminate the same face.
float pores() {
    float close = 1.0 - smoothstep(0.0007, 0.002, length(fwidth(rest)));
    return close > 0.0 ? tissue(rest * 955.0) * close : 0.0;
}

// Wrap red light farther around the terminator. The two highlights have different roughness.
vec3 skinLight(vec3 base, vec3 n, vec3 v, vec3 l, float pore) {
    float nl = dot(n, l);
    vec3 wrap = vec3(0.56, 0.33, 0.26);
    vec3 diffuse = max(vec3(0.0), (nl + wrap) / (1.0 + wrap));
    float tissueLight = tint.b * max(0.0, -nl) * (1.0 - max(0.0, dot(n, v)));
    diffuse += vec3(0.55, 0.12, 0.08) * tissueLight;
    float nh = max(0.0, dot(n, normalize(v + l)));
    float wet = secondary.y;
    float oil = secondary.x;
    float specular = (0.028 + 0.054 * oil) * pow(nh, 24.0);
    specular += (0.017 + 0.068 * oil + 0.20 * wet) * pow(nh, 119.0);
    base *= 1.0 + 0.095 * pore;
    specular *= 1.0 + 0.71 * pore;
    specular *= smoothstep(-0.15, 0.46, nl) * (1.0 - beard() * 0.7);
    return base * diffuse + specular;
}
