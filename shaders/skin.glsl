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

// The skin stores where a beard grows on the jaw and above the lip.
float beard() {
    return (fieldCode() & 7) > 0 ? max(tint.r, tint.g) : 0.0;
}

// Tint the skin and draw single short hairs on it. Only the hairs differ in tone, or their cells would show in a light beard.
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
    float alpha = (fieldCode() & 7) == 1 ? 0.33 : 0.78;
    float vary = (seed - 0.5) * hair * fade;
    float coverage = alpha + fade * (hair - 0.10) * 0.59 + 0.11 * vary;
    vec3 tone = detail.rgb * (0.78 + 0.62 * vary);
    return mix(skin, tone, clamp(coverage * density, 0.0, 1.0));
}

// Vary radius, placement and pigment independently. Filter spots smaller than one pixel.
float freckleLayer(vec2 p, float amount) {
    float footprint = length(fwidth(p));
    vec2 cell = floor(p);
    vec2 center = vec2(grain(vec3(cell, 1.0)), grain(vec3(cell, 2.0)));
    vec2 delta = fract(p) - 0.5 - (center - 0.5) * 0.57;
    float radius = 0.083 + 0.125 * grain(vec3(cell, 3.0));
    float edge = 0.045 + 0.37 * footprint;
    float spot = 1.0 - smoothstep(radius - edge, radius + edge, length(delta));
    float pigment = smoothstep(0.91, 1.28, grain(vec3(cell, 4.0)) + 0.16 * amount);
    return spot * pigment * (1.0 - smoothstep(0.22, 0.66, footprint));
}

vec3 skinColor(vec3 base) {
    // Keep detail in shaded areas of the diffuse maps before applying scene lighting.
    float luminance = dot(base, vec3(0.26, 0.63, 0.11));
    base = mix(base, sqrt(base), 0.24 * (1.0 - smoothstep(0.17, 0.51, luminance)));
    float area = length(fwidth(rest));
    float close = 1.0 - smoothstep(0.0015, 0.005, area);
    float flush = tint.b;
    if (close > 0.0) {
        float patches = tissue(rest * 143.0);
        float flecks = tissue(rest * 610.0);
        flush += close * (patches * 0.50 + flecks * 0.26);
        base *= 1.0 - close * (0.046 * flecks + 0.075 * tint.b * smoothstep(0.26, 0.45, flecks));
    }
    base *= 1.0 + vec3(0.039, -0.066, -0.062) * flush;
    base *= 1.0 + vec3(0.035, -0.065, -0.035) * secondary.y;
    if (detail.w > 0.0 && (fieldCode() & 64) != 0) base = cosmetics(base);
    float amount = float(fieldCode() >> 3 & 7);
    if (amount > 0.0 && close > 0.0) {
        float cheek = smoothstep(0.063, 0.116, -rest.z) * smoothstep(0.02, 0.79, tint.b);
        vec2 face = rest.xy;
        face.x += sign(rest.x) * max(rest.z + 0.13, 0.0) * 0.54;
        float spots = freckleLayer(face * 220.0, amount) + 0.69 * freckleLayer(face * 353.0, amount);
        base *= 1.0 - vec3(0.31, 0.46, 0.53) * spots * cheek * close;
    }
    if ((fieldCode() & 7) > 0) base = stubble(base, beard());
    return base;
}

// Preserve color in bright faces and pale hair under overlapping lights.
vec3 softHighlights(vec3 color) {
    float peak = max(color.r, max(color.g, color.b));
    float excess = max(0.0, peak - 0.79);
    return color * (1.0 - excess * excess / ((0.21 + excess) * max(peak, 0.79)));
}

// Sample once per pixel, even when several lights illuminate the same face.
float pores() {
    float close = 1.0 - smoothstep(0.0007, 0.002, length(fwidth(rest)));
    return close > 0.0 ? tissue(rest * 955.0) * close : 0.0;
}

// The two highlights have different roughness.
vec3 skinLight(vec3 base, vec3 n, vec3 v, vec3 l, float pore) {
    float nl = dot(n, l);
    vec3 diffuse = received(n, l);
    if (skinDepth == 0.0) diffuse += vec3(0.55, 0.12, 0.08) * tint.b * max(0.0, -nl) * (1.0 - max(0.0, dot(n, v)));
    float nh = max(0.0, dot(n, normalize(v + l)));
    float wet = secondary.y * (1.0 - matte) + gleam;
    float oil = secondary.x * (1.0 - matte) + gleam;
    float specular = (0.028 + 0.054 * oil) * pow(nh, 24.0);
    specular += (0.017 + 0.068 * oil + 0.20 * wet) * pow(nh, 119.0);
    if (glitter > 0.0) specular += 1.6 * glitter * pow(max(0.0, dot(normalize(n + 0.9 * sparkle), normalize(v + l))), 60.0);
    base *= 1.0 + 0.095 * pore;
    specular *= 1.0 + 0.71 * pore;
    specular *= smoothstep(-0.15, 0.46, nl) * (1.0 - beard() * 0.7);
    return base * diffuse + specular;
}
