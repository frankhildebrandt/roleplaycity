#version 330

#include "frame.glsl"
#include "lamp_block.glsl"
out vec2 corner;
flat out vec3 glow;
flat out vec2 core;
flat out vec2 halo;
vec3 position;
vec3 sunLight, domeLight, airLight, zenithLight, emberLight;

#include "light.glsl"
#include "air.glsl"

// Farther lamps cover no fewer pixels, so from here on they get dimmer instead.
const float fading = 1100.0;

// Up to the first distance the shining glass of a lamp is large enough to see. Its light often hangs a little below it.
const vec2 glassEnds = vec2(70.0, 150.0);

// Keep the glow just in front of its own housing for the depth test.
const float depthBias = 0.4;

// Moist air at the lamp widens the halo. Keep the point inside it the same size, even at the minimum angular radius.
float shapeHalo(float dist) {
    const float clearRadius = 1.2;
    visitWeather(position.xz);
    float moisture = clamp(weather.z + 0.35 * weather.y, 0.0, 1.0);
    float remote = smoothstep(glassEnds.x, glassEnds.y, dist);
    float minimum = max(clearRadius, 0.007 * dist);
    float radius = max(minimum, mix(clearRadius, 2.6, moisture));
    float scale = radius / minimum;
    core = vec2(0.9 * remote, 70.0 * scale * scale);
    halo = vec2(mix(0.012, 0.022, moisture), mix(0.6, 0.05, remote));
    return radius;
}

// The camera-facing square crosses the 12 cm near plane all at once. Fade it by its depth after the housing offset.
void main() {
    gl_Position = vec4(2.0, 2.0, 2.0, 1.0);
    gl_ClipDistance[0] = 1.0;
    Lamp source = lamp[gl_InstanceID];
    position = source.position;
    vec3 ray = position - eye;
    float dist = length(ray);
    if (source.halo == 0.0 || dist <= depthBias) return;
    vec4 center = viewProjection * vec4(position - origin - ray / dist * depthBias, 1.0);
    float visibility = smoothstep(0.13, 0.8, center.w);
    if (visibility <= 0.0) return;
    float power = mix(1.0, skySun.w, max(source.halo - 1.0, 0.0)) * min(1.0, fading / dist) * (1.0 - haloFade);
    glow = source.light * (power * visibility) * (1.0 - hazeAt(dist));
    float size = shapeHalo(dist);
    corner = vec2(gl_VertexID & 1, gl_VertexID >> 1) * 2.0 - 1.0;
    vec2 focal = vec2(length(vec3(viewProjection[0][0], viewProjection[1][0], viewProjection[2][0])),
                      length(vec3(viewProjection[0][1], viewProjection[1][1], viewProjection[2][1])));
    gl_Position = center + vec4(corner * size * focal, 0.0, 0.0);
    gl_ClipDistance[0] = mirrorDistance(position - origin);
}
