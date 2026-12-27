#version 330

in vec3 position;
in vec3 normal;
in vec4 tint;
in vec3 shadow;
uniform vec3 sun;
uniform vec3 eye;
uniform float time;
uniform int lampCount;
uniform vec4 lamp[8];
uniform vec3 radiance[8];
uniform sampler2D shadowMap;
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

void main() {
    vec3 n = normalize(normal);
    float incidence = max(dot(n, sun), 0.0);
    float light = incidence * (1.0 - shade(incidence));
    vec3 ambient = vec3(0.62, 0.68, 0.76) + 0.09 * n.y + 0.035 * n.x;
    vec3 rgb = tint.rgb * (ambient + vec3(0.49, 0.41, 0.30) * light);
    for (int i = 0; i < lampCount; ++i) {
        vec3 delta = lamp[i].xyz - position;
        float d2 = max(0.001, dot(delta, delta));
        float falloff = max(0.0, 1.0 - d2 * lamp[i].w);
        float diffuse = max(0.0, dot(n, delta) * inversesqrt(d2));
        rgb += tint.rgb * radiance[i] * (0.18 + 0.82 * diffuse) * falloff * falloff;
    }
    if (tint.a < 0.01) rgb = tint.rgb;
    if (tint.a > 0.01 && tint.a < 0.02) {
        vec2 p = position.xz;
        float ripples = sin(p.y * 22.0 + 1.7 * time + sin(3.0 * p.x)) + sin(p.x * 5.0 - time + p.y * 8.0);
        rgb += vec3(0.16, 0.23, 0.26) * smoothstep(1.58, 2.0, ripples);
    }
    float haze = smoothstep(16.0, 140.0, length(position - eye));
    finalColor = vec4(mix(rgb, vec3(0.78, 0.87, 0.91), haze), 1.0);
}
