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
    return beardCoverage(mod(detail.w, 8.0), tint.rg, rest.x);
}

// Short directional fibers on a shell that follows the animated jaw.
vec3 beardColor(out float opacity) {
    float density = beard();
    if (density < 0.06 || !gl_FrontFacing) discard;
    float reach = 1.0 - smoothstep(0.001, 0.004, length(fwidth(rest)));
    vec3 guide = vec3(abs(rest.x) + 0.19 * rest.y, 0.22 * rest.y, rest.z * 0.7);
    guide.x += 0.00072 * tissue(rest * 149.0);
    float body = tissue(guide * 484.0);
    float fiber = tissue(guide * 1430.0) * reach;
    opacity = smoothstep(0.13, 0.87, density + 0.33 * fiber + 0.22 * body);
    if (opacity < 0.03) discard;
    return colDiffuse.rgb * (0.85 + 0.37 * body + 0.59 * fiber);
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
    float alpha = mod(detail.w, 8.0) == 1.0 ? 0.24 : 0.78;
    float coverage = alpha + fade * ((hair - 0.10) * 0.59 + (seed - 0.5) * 0.11);
    vec3 tone = detail.rgb * (0.78 + (seed - 0.5) * 0.62 * fade);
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
    if (detail.w >= 64.0) base = cosmetics(base);
    float amount = mod(floor(detail.w / 8.0), 8.0);
    if (amount > 0.0 && close > 0.0) {
        float cheek = smoothstep(0.063, 0.116, -rest.z) * smoothstep(0.02, 0.79, tint.b);
        vec2 face = rest.xy;
        face.x += sign(rest.x) * max(rest.z + 0.13, 0.0) * 0.54;
        float spots = freckleLayer(face * 220.0, amount) + 0.69 * freckleLayer(face * 353.0, amount);
        base *= 1.0 - vec3(0.31, 0.46, 0.53) * spots * cheek * close;
    }
    if (mod(detail.w, 8.0) > 0.0) base = stubble(base, beard());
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
