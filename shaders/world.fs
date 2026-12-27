#version 330

in vec3 position;
in vec3 normal;
in vec4 tint;
in vec3 shadow;
in vec2 uv;
in float height;
uniform vec3 sun;
uniform vec3 eye;
uniform float time;
uniform int lampCount;
uniform vec4 lamp[8];
uniform vec3 radiance[8];
uniform sampler2D shadowMap;
uniform sampler2D texture0;
uniform vec4 colDiffuse;
uniform vec4 detail;
uniform int surface;
uniform int pass;
out vec4 finalColor;

float shade(float incidence) {
    vec2 edge = abs(shadow.xy * 2.0 - 1.0);
    if (max(edge.x, edge.y) >= 1.0 || incidence < 0.01) return 0.0;
    float bias = max(0.000018, 0.000080 * (1.0 - incidence));
    float result = 0.0;
    vec2 texel = 1.0 / vec2(textureSize(shadowMap, 0));
    for (int x = -1; x <= 1; ++x)
        for (int y = -1; y <= 1; ++y)
            result += step(texture(shadowMap, shadow.xy + texel * vec2(x,y)).r, shadow.z - bias);
    return result / 9.0 * (1.0 - smoothstep(0.82, 1.0, max(edge.x, edge.y)));
}

vec3 stubble(vec3 skin) {
    float density = detail.w == 2.0 ? tint.g : max(tint.r, tint.g);
    vec2 p = uv * vec2(4300.0, 3300.0);
    vec2 cell = floor(p);
    float seed = fract(52.982 * fract(dot(cell, vec2(0.06711, 0.00584))));
    float strand = mix(seed, 0.48, smoothstep(0.9, 3.0, length(fwidth(p))));
    float coverage = detail.w == 1.0 ? 0.38 : 0.91;
    float opacity = min(1.0, coverage * density * (0.5 + strand));
    return mix(skin, detail.rgb * (0.34 + 0.68 * strand), opacity);
}

vec3 albedo(out float opacity) {
    opacity = 1.0;
    if (surface == 0) return tint.rgb;
    vec4 texel = texture(texture0, uv);
    if (texel.a < 0.04 || (pass == 1 && texel.a < 0.5)) discard;
    if (surface == 1 && detail.w > 0.0) return stubble(texel.rgb * colDiffuse.rgb);
    if (surface == 9) opacity = texel.a;
    if (surface == 3) {
        if (texel.a < 0.5) discard;
        return pow(texel.rgb, vec3(0.82));
    }
    if (surface == 6) {
        opacity = texel.a * 0.58;
        return vec3(0.105, 0.063, 0.051);
    }
    if (surface == 2 || surface == 5 || surface == 8) {
        float strand = dot(texel.rgb, vec3(0.25, 0.62, 0.13));
        if (surface == 5) {
            opacity = min(1.0, texel.a * 1.30);
            return colDiffuse.rgb * (0.33 + strand * 2.0);
        }
        if (surface == 2 && texel.a < 0.73) discard;
        if (surface == 8) {
            if (texel.a >= 0.73) discard;
            opacity = texel.a;
        }
        float brightness = 0.23 + 2.82 * strand / (1.0 + 1.27 * strand * strand);
        return colDiffuse.rgb * brightness;
    }
    if (surface == 4) {
        vec3 dyed = vec3(dot(texel.rgb, vec3(0.23, 0.63, 0.14))) * colDiffuse.rgb * 1.55;
        if (colDiffuse.r + colDiffuse.g + colDiffuse.b > 2.99) return texel.rgb;
        return mix(texel.rgb, dyed, smoothstep(0.93, 1.07, height));
    }
    return texel.rgb * colDiffuse.rgb;
}

// Two softbox reflections on the cornea of the paired iris atlas.
vec3 eyeLight(vec3 rgb, vec3 base) {
    vec2 pupil = uv.x > 0.5 ? vec2(0.705, 0.297) : vec2(0.295, 0.702);
    vec2 iris = uv - pupil;
    float glint = 1.0 - smoothstep(0.007, 0.023, length(iris - vec2(-0.034, -0.035)));
    glint += 0.5 * (1.0 - smoothstep(0.003, 0.013, length(iris - vec2(0.051, -0.014))));
    return mix(rgb, base, 0.38) + vec3(0.91, 0.94, 1.0) * glint;
}

vec3 portrait(vec3 base, vec3 n, vec3 v) {
    vec3 key = normalize(vec3(0.65, 0.78, -0.75));
    vec3 rim = normalize(vec3(-0.74, 0.44, 0.65));
    float wrap = surface == 1 ? 0.31 : 0.13;
    float diffuse = max(0.0, (dot(n, key) + wrap) / (1.0 + wrap));
    float edge = pow(1.0 - clamp(dot(n, v), 0.0, 1.0), 2.0);
    float back = max(0.0, dot(n, rim));
    vec3 bounce = vec3(0.38, 0.435, 0.49) + 0.095 * n.y;
    vec3 light = bounce + vec3(0.80, 0.69, 0.58) * diffuse;
    light += vec3(0.52, 0.71, 0.77) * back;
    float gloss = surface == 3 ? 0.48 : (surface == 1 ? 0.044 : 0.022);
    float specular = pow(max(dot(n, normalize(v + key)), 0.0), surface == 3 ? 160.0 : 32.0);
    return base * light + gloss * specular + vec3(0.20, 0.30, 0.33) * edge * back;
}

void main() {
    float opacity;
    vec3 base = albedo(opacity);
    if (pass == 1) {
        finalColor = vec4(1.0);
        return;
    }
    vec3 n = normalize(normal);
    if (surface != 0 && !gl_FrontFacing) n = -n;
    if (pass == 2) {
        vec3 color = portrait(base, n, normalize(eye - position));
        if (surface == 3) color = eyeLight(color, base);
        finalColor = vec4(color, opacity);
        return;
    }
    float incidence = max(dot(n, sun), 0.0);
    float light = incidence * (1.0 - shade(incidence));
    vec3 ambient = vec3(0.62, 0.68, 0.76) + 0.09 * n.y + 0.035 * n.x;
    vec3 rgb = base * (ambient + vec3(0.49, 0.41, 0.30) * light);
    for (int i = 0; i < lampCount; ++i) {
        vec3 delta = lamp[i].xyz - position;
        float d2 = max(0.001, dot(delta, delta));
        float falloff = max(0.0, 1.0 - d2 * lamp[i].w);
        float diffuse = max(0.0, dot(n, delta) * inversesqrt(d2));
        rgb += base * radiance[i] * (0.18 + 0.82 * diffuse) * falloff * falloff;
    }
    if (surface == 0 && tint.a < 0.01) rgb = tint.rgb;
    if (surface == 0 && tint.a > 0.01 && tint.a < 0.02) {
        vec2 p = position.xz;
        float ripples = sin(p.y * 22.0 + 1.7 * time + sin(3.0 * p.x)) + sin(p.x * 5.0 - time + p.y * 8.0);
        rgb += vec3(0.16, 0.23, 0.26) * smoothstep(1.58, 2.0, ripples);
    }
    float haze = smoothstep(16.0, 140.0, length(position - eye));
    if (surface == 3) rgb = eyeLight(rgb, base);
    finalColor = vec4(mix(rgb, vec3(0.78, 0.87, 0.91), haze), opacity);
}
