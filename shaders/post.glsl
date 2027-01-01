#include "projection.glsl"
#include "tone.glsl"
#include "beyond_white.glsl"
#include "confusion.glsl"
in vec2 fragTexCoord;
out vec4 finalColor;
uniform sampler2D texture0;
uniform sampler2D depthMap;
uniform mat4 cameraProjection;
uniform mat4 previousClip;
#ifndef RPC_GPU
uniform float aperture; // of a real lens, see confusion.glsl
#endif
uniform vec3 lens; // shutter fraction, defocus strength, focal distance in metres
uniform vec3 lightDirection;
uniform int rayCount;
uniform int antialias; // 0 keeps the picture, 1 smooths its edges, 2 sharpens what several frames blurred
uniform bool lightBlur; // the film collected light, so blur it as light too
uniform bool entranced; // the player is intoxicated, the next three describe how
uniform bool glowing;   // the display can show light beyond white, so alpha tells how far a pixel goes there
uniform vec4 drift;     // roll in radians, distance to a second image, depth and phase of the ripple
uniform vec4 veil;      // colour fringe, dark rim, mist, added saturation
uniform vec4 tone;      // share of red, green and blue to add, zoom that hides the bent rim

float nearDistance() {
#ifdef RPC_GPU
    return cameraProjection[3][2] / (cameraProjection[2][2] + 1.0);
#else
    return cameraProjection[3][2] / (cameraProjection[2][2] - 1.0);
#endif
}

// Recover positive axial distance from the actual perspective matrix.
float depthAt(vec2 uv) {
    float raw = textureLod(depthMap, renderUV(uv), 0.0).r;
#ifdef RPC_GPU
    return cameraProjection[3][2] / (raw + cameraProjection[2][2]);
#else
    float z = raw * 2.0 - 1.0;
    return -cameraProjection[3][2] / max(0.000001, -z - cameraProjection[2][2]);
#endif
}

vec2 focalScale() {
    return vec2(cameraProjection[0][0], cameraProjection[1][1]);
}

vec3 viewPosition(vec2 uv) {
    vec2 ray = (uv * 2.0 - 1.0 + cameraProjection[2].xy) / focalScale();
    return vec3(ray, -1.0) * depthAt(uv);
}

vec3 colorAt(vec2 uv) {
    return textureLod(texture0, renderUV(uv), 0.0).rgb;
}

#include "post_contacts.glsl"
#include "post_lens.glsl"
#include "post_trance.glsl"
#ifdef RPC_GPU
#include "post_heat.glsl"
#endif

// Most of the time nothing bends or blurs the picture. RPC_STILL then leaves everything out except for the edges.
void main() {
    vec2 size = vec2(textureSize(texture0, 0));
#ifdef RPC_STILL
    vec3 color = edged(fragTexCoord, 1.0 / size, colorAt(fragTexCoord));
#else
    vec2 uv = entranced ? tranceUV(fragTexCoord, size.x / size.y) : fragTexCoord;
#ifdef RPC_GPU
    if (heatStrength > 0.0 || columnCount > 0) uv = heatUV(uv, size);
#endif
    vec3 position = viewPosition(uv);
    float shade = rayCount > 0 ? contactShadow(position) : 0.0;
    vec3 color = lensColor(uv, position, size) * (1.0 - shade);
    if (entranced) color = tranceColor(uv, color, size);
#endif
    finalColor = vec4(color, glowing ? 1.0 - beyondWhite(color) : 1.0);
}
