#version 330

#include "projection.glsl"
#include "tone.glsl"
in vec2 fragTexCoord;
out vec4 finalColor;
uniform sampler2D texture0;
uniform sampler2D depthMap;
uniform mat4 cameraProjection;
uniform mat4 previousClip;
uniform vec3 lens; // shutter fraction, defocus strength, focal distance in metres
uniform vec3 lightDirection;
uniform int rayCount;
uniform bool antialias;
uniform bool lightBlur; // the film collected light, so blur it as light too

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

void main() {
    vec2 size = vec2(textureSize(texture0, 0));
    vec3 position = viewPosition(fragTexCoord);
    float shade = rayCount > 0 ? contactShadow(position) : 0.0;
    vec3 color = lensColor(fragTexCoord, position, size);
    finalColor = vec4(color * (1.0 - shade), 1.0);
}
