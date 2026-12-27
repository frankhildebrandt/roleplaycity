#version 330

in vec3 position;
in vec3 normal;
in vec4 tint;
in vec3 shadow;
in vec2 uv;
in vec2 secondary;
in vec3 fiber;
in vec3 rest;
in vec3 screen;
uniform sampler2D reflectionMap;
uniform vec2 reflectionPlane;
uniform vec3 sun;
uniform vec4 skySun;
uniform vec4 weather;
uniform float fogDistance;
uniform vec3 eye;
uniform float time;
uniform int lampCount;
uniform vec4 lamp[8];
uniform vec3 radiance[8];
uniform int contactCount;
uniform vec3 contact[64];
uniform sampler2D shadowMap;
uniform sampler2D texture0;
uniform vec4 colDiffuse;
uniform vec4 detail;
uniform int surface;
uniform int pass;
out vec4 finalColor;

#include "beard.glsl"
#include "cosmetics.glsl"
#include "skin.glsl"
#include "layers.glsl"
#include "hair.glsl"
#include "landscape.glsl"
#include "sky.glsl"
#include "weather.glsl"

// Local ambient occlusion stays under planted feet even under roofs or in diffuse light.
float contactShade(float dist) {
    float strength = 0.0;
    for (int i = 0; i < contactCount; ++i) {
        vec3 from = position - contact[2*i];
        if (dot(from, from) > 0.64) continue;
        vec3 edge = contact[2*i + 1] - contact[2*i];
        float u = clamp(dot(from, edge) / max(0.0001, dot(edge, edge)), 0.0, 1.0);
        vec3 delta = from - u * edge;
        float d2 = dot(delta.xz, delta.xz);
        float fade = exp2(-12.0 * abs(delta.y));
        strength = max(strength, fade * (0.36 * exp2(-89.0 * d2) + 0.13 * exp2(-11.0 * d2)));
    }
    return 1.0 - strength * (1.0 - smoothstep(7.5, 11.0, dist));
}

// The portrait light covers a single person, with a wider penumbra than the sun.
float studioShadow(vec3 n, vec3 key) {
    if (pass != 3 || any(greaterThan(abs(shadow.xy - 0.5), vec2(0.49)))) return 0.0;
    float bias = 0.00042 + 0.00078 * (1.0 - max(0.0, dot(n, key)));
    vec2 delta = vec2(0.00124, 0.0);
    const mat2 spiral = mat2(-0.73737, 0.67549, -0.67549, -0.73737);
    float result = 0.0;
    for (int i = 0; i < 24; ++i) {
        float depth = texture(shadowMap, shadow.xy + delta * sqrt(float(i) + 0.4)).r;
        result += smoothstep(0.0, 0.00185, shadow.z - bias - depth);
        delta = spiral * delta;
    }
    return result / 24.0;
}

float shade(float incidence) {
    vec2 edge = abs(shadow.xy * 2.0 - 1.0);
    // Skin and hair still catch light at grazing angles. Keep the shadow test continuous there.
    if (max(edge.x, edge.y) >= 1.0 || (surface == 0 && incidence < 0.01)) return 0.0;
    float bias = max(0.000018, 0.000080 * (1.0 - incidence));
    float result = 0.0;
    vec2 texel = 1.0 / vec2(textureSize(shadowMap, 0));
    for (int x = -1; x <= 1; ++x)
        for (int y = -1; y <= 1; ++y)
            result += step(texture(shadowMap, shadow.xy + texel * vec2(x,y)).r, shadow.z - bias);
    return result / 9.0 * (1.0 - smoothstep(0.82, 1.0, max(edge.x, edge.y)));
}

vec3 albedo(out float opacity) {
    opacity = 1.0;
    if (surface == 14) return layerColor();
    if (surface == 0) return tint.rgb;
    if (surface == 12) return pass == 1 ? vec3(1.0) : texture(texture0, uv).rgb * colDiffuse.rgb;
    if (surface == 11) return beardColor(opacity);
    if (surface == 10) return lockColor(opacity);
    vec4 texel = texture(texture0, uv, hair() ? -0.65 : -0.15);
    if (texel.a < 0.04 || (pass == 1 && texel.a < 0.5)) discard;
    if (surface == 1 && pass != 1) return skinColor(texel.rgb * colDiffuse.rgb);
    if (surface == 9) {
        opacity = texel.a;
        // The reading glasses store the lenses in their own atlas quadrant.
        if (detail.w == 1.0 && uv.x > 0.5 && uv.y > 0.5) {
            if (pass == 1) discard;
            float facing = abs(dot(normalize(normal), normalize(eye - position)));
            opacity *= 0.10 + 0.55 * pow(1.0 - min(1.0, facing), 5.0);
        }
    }
    if (surface == 3) {
        if (texel.a < 0.5) discard;
        return mix(texel.rgb, vec3(dot(texel.rgb, vec3(0.26, 0.63, 0.11))), 0.24);
    }
    if (surface == 6) return lashColor(texel.a, opacity);
    if (hair()) return hairColor(texel, opacity);
    if (surface == 5) {
        float strand = dot(texel.rgb, vec3(0.25, 0.62, 0.13));
        opacity = min(1.0, texel.a * 1.30);
        return colDiffuse.rgb * (0.33 + strand * 2.0);
    }
    if (surface == 4) {
        float shade = dot(texel.rgb, vec3(0.23, 0.63, 0.14));
        vec3 fabric = secondary.x > 0.5 ? detail.rgb : colDiffuse.rgb;
        if (fabric == vec3(1)) return texel.rgb;
        return fabric * shade * (secondary.x > 0.5 ? 1.78 : 1.42);
    }
    return texel.rgb * colDiffuse.rgb;
}

// Two softbox reflections on the cornea of the paired iris atlas.
vec3 eyeLight(vec3 rgb, vec3 base) {
    vec2 pupil = uv.x > 0.5 ? vec2(0.705, 0.297) : vec2(0.295, 0.702);
    vec2 iris = uv - pupil;
    float glint = 1.0 - smoothstep(0.005, 0.018, length(iris - vec2(-0.036, -0.037)));
    glint += 0.32 * (1.0 - smoothstep(0.003, 0.012, length(iris - vec2(0.051, -0.014))));
    float radius = length(iris);
    vec3 color = mix(rgb, base, 0.14) * (0.57 + 0.39 * smoothstep(-0.066, 0.009, iris.y));
    color *= 1.0 + 0.14 * (1.0 - smoothstep(0.06, 0.11, radius));
    color = mix(vec3(0.026, 0.020, 0.017), color, smoothstep(0.032, 0.047, radius));
    return color + vec3(0.81, 0.86, 0.94) * glint;
}

vec3 portrait(vec3 base, vec3 n, vec3 v) {
    vec3 key = normalize(vec3(0.65, 0.78, -0.75));
    vec3 rim = normalize(vec3(-0.74, 0.44, 0.65));
    float visibility = 1.0 - (hair() ? 0.27 : 0.67) * studioShadow(n, key);
    float diffuse = max(0.0, (dot(n, key) + 0.13) / 1.13);
    float edge = pow(1.0 - clamp(dot(n, v), 0.0, 1.0), 2.0);
    float back = max(0.0, dot(n, rim));
    vec3 bounce = vec3(0.38, 0.435, 0.49) + 0.095 * n.y;
    if (surface == 1) {
        vec3 fill = vec3(0.42, 0.45, 0.51) + 0.061 * n.y;
        vec3 lit = skinLight(base, n, v, key, pores()) * vec3(0.71, 0.67, 0.63) * visibility;
        return softHighlights(base * fill + lit + (base + 0.31 * edge) * vec3(0.49, 0.67, 0.72) * back);
    }
    vec3 light = bounce + vec3(0.80, 0.69, 0.58) * diffuse * visibility;
    light += vec3(0.52, 0.71, 0.77) * back;
    float gloss = surface == 3 ? 0.14 : 0.022;
    float specular = pow(max(dot(n, normalize(v + key)), 0.0), surface == 3 ? 160.0 : 32.0);
    vec3 edgeColor = hair() ? base * vec3(0.23, 0.31, 0.38) : vec3(0.20, 0.30, 0.33);
    vec3 color = base * light + gloss * specular * visibility + edgeColor * edge * back;
    if (hair()) color += hairSheen(base, n, v, key) * visibility + hairSheen(base, n, v, rim) * 0.64;
    return hair() || surface == 11 ? softHighlights(color) : color;
}

void main() {
    if (surface == 13) {
        finalColor = rainColor();
        return;
    }
    float opacity;
    vec3 base = albedo(opacity);
    if (pass == 1) {
        finalColor = vec4(1.0);
        return;
    }
    if (pass == 0 && reflectionPlane.y < 0.0 && position.y < reflectionPlane.x + 0.025) discard;
    float dist = length(position - eye);
    if (surface == 0) {
        if (tint.a > 0.029 && tint.a < 0.034) {
            finalColor = vec4(skyColor(normalize(position - eye)), 1.0);
            return;
        }
        if (tint.a > 0.06 && tint.a < 0.065) base = landscape(base, dist);
        if (tint.a > 0.069 && tint.a < 0.072) base = foliage(base, dist);
        if (tint.a > 0.077 && tint.a < 0.080) base = streetMaterial(base, dist);
    }
    vec3 n = normalize(normal);
    if (surface != 0 && !gl_FrontFacing && !hair()) n = -n;
    if (pass >= 2) {
        vec3 color = portrait(base, n, normalize(eye - position));
        if (surface == 3) color = eyeLight(color, base);
        finalColor = vec4(color, opacity);
        return;
    }
    float incidence = max(dot(n, sun), 0.0);
    float visibility = 1.0 - shade(incidence);
    float day = daylight();
    float direct = smoothstep(0.0, 0.155, abs(skySun.y)) * (1.0 - 0.93 * weather.x);
    vec3 glow = mix(vec3(0.106, 0.151, 0.234), vec3(0.75, 0.59, 0.435), day);
    glow += dusk() * vec3(0.18, 0.015, -0.15);
    vec3 directColor = glow * direct * visibility;
    vec3 v = normalize(eye - position);
    float pore = surface == 1 ? pores() : 0.0;
    vec3 ambient = mix(vec3(0.143, 0.185, 0.282), vec3(0.56, 0.606, 0.69), day);
    ambient += dusk() * vec3(0.054, 0.018, -0.012);
    ambient *= (1.0 + 0.15 * n.y + 0.045 * n.x) * (1.0 - 0.24 * weather.y);
    vec3 rgb = base * (ambient + directColor * incidence);
    if (surface == 1)
        rgb = base * ambient + skinLight(base, n, v, sun, pore) * directColor;
    if (hair()) rgb += hairSheen(base, n, v, sun) * visibility * direct * (0.18 + 0.82 * day);
    if (reflectionPlane.y >= 0.0) rgb = wetGround(rgb, n, v, dist, visibility);
    for (int i = 0; i < lampCount; ++i) {
        vec3 delta = lamp[i].xyz - position;
        float d2 = max(0.001, dot(delta, delta));
        float falloff = max(0.0, 1.0 - d2 * lamp[i].w);
        if (falloff == 0.0) continue;
        vec3 l = delta * inversesqrt(d2);
        vec3 energy = radiance[i] * falloff * falloff;
        if (surface == 1) {
            rgb += skinLight(base, n, v, l, pore) * energy * 0.69;
        } else {
            rgb += base * energy * (0.18 + 0.82 * max(0.0, dot(n, l)));
            if (surface == 0 && weather.w > 0.02 && n.y > 0.9 && tint.a > 0.06 && tint.a < 0.08)
                rgb += energy * weather.w * pow(max(dot(l, reflect(-v, n)), 0.0), 24.0);
            if (hair()) rgb += hairSheen(base, n, v, l) * energy * 0.62;
        }
    }
    if (surface == 0 && tint.a < 0.01) rgb = tint.rgb;
    if (surface == 0 && tint.a > 0.093 && tint.a < 0.096) {
        rgb = mix(rgb * vec3(0.69, 0.77, 0.95), tint.rgb, skySun.w);
    }
    if (surface == 0 && tint.a > 0.085 && tint.a < 0.088) {
        vec3 room = mix(vec3(0.94, 0.65, 0.31), vec3(0.97, 0.81, 0.57), smoothstep(0.28, 0.44, base.r));
        float power = 0.74 + 0.15 * sin(position.y * 1.46) + 0.08 * cos(position.x * 2.4);
        rgb = mix(rgb, room * power, 1.0 - smoothstep(-0.15, 0.13, skySun.y));
    }
    if (surface == 0 && tint.a > 0.01 && tint.a < 0.02) {
        vec2 p = position.xz;
        float ripples = sin(p.y * 22.0 + 1.7 * time + sin(3.0 * p.x)) + sin(p.x * 5.0 - time + p.y * 8.0);
        rgb += vec3(0.16, 0.23, 0.26) * smoothstep(1.58, 2.0, ripples);
    }
    if (surface == 0 && tint.a > 0.021 && tint.a < 0.026) rgb = seaColor(-v, dist);
    if (dist < 11.0 && n.y > 0.65 && (surface == 0 || surface == 12)) rgb *= contactShade(dist);
    float haze = hazeAt(dist);
    if (surface == 1 || hair() || surface == 11) rgb = softHighlights(rgb);
    if (surface == 3) rgb = eyeLight(rgb, base);
    finalColor = vec4(mix(rgb, horizonColor(), haze), opacity);
}
