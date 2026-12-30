#version 330

#include "frame.glsl"
#include "lamp_block.glsl"
out vec2 corner;
flat out vec3 glow;
flat out float spread;
flat out float remote;
vec3 position;
vec3 sunLight, domeLight, airLight, zenithLight, emberLight;

#include "light.glsl"
#include "air.glsl"

// Farther lamps cover no fewer pixels, so from here on they get dimmer instead.
const float fading = 1100.0;

// Up to the first distance the shining glass of a lamp is large enough to see. Its light often hangs a little below it.
const vec2 glassEnds = vec2(70.0, 150.0);

// A square facing the camera around each lamp in the open, never smaller than a few pixels.
void main() {
    Lamp source = lamp[gl_InstanceID];
    corner = vec2(gl_VertexID & 1, gl_VertexID >> 1) * 2.0 - 1.0;
    position = source.position;
    vec3 ray = position - eye;
    float dist = length(ray);
    spread = clamp(weather.z + 0.35 * weather.y, 0.0, 1.0);
    remote = smoothstep(glassEnds.x, glassEnds.y, dist);
    float size = max(mix(1.2, 2.6, spread), 0.007 * dist) * source.halo;
    glow = source.light * mix(1.0, skySun.w, source.distant) * (1.0 - hazeAt(dist)) * min(1.0, fading / dist);
    vec4 center = viewProjection * vec4(position - origin - ray / dist * 0.4, 1.0);
    vec2 focal = vec2(length(vec3(viewProjection[0][0], viewProjection[1][0], viewProjection[2][0])),
                      length(vec3(viewProjection[0][1], viewProjection[1][1], viewProjection[2][1])));
    gl_Position = center + vec4(corner * size * focal, 0.0, 0.0);
    gl_ClipDistance[0] = mirrorDistance(position - origin);
}
