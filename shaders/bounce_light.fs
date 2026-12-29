#version 330

#include "projection.glsl"
in vec2 fragTexCoord;
out vec4 finalColor;
uniform sampler2D scene;
uniform sampler2D albedoMap;  // square root of the share that a surface reflects

// The strongest light that falls on a surface. Whatever exceeds its reflection is a lamp or a glint, and lamps
// already shine on their surroundings by themselves.
const float strongest = 2.5;

// Shrink the reflected light of the scene to a quarter of its size.
void main() {
    vec2 at = renderUV(fragTexCoord), step = 1.0 / vec2(textureSize(scene, 0));
    vec3 sum = vec3(0.0);
    for (int i = 0; i < 4; ++i) {
        vec2 place = at + (vec2(i & 1, i >> 1) * 2.0 - 1.0) * step;
        vec3 root = textureLod(albedoMap, place, 0.0).rgb;
        sum += min(textureLod(scene, place, 0.0).rgb, strongest * root * root);
    }
    finalColor = vec4(0.25 * sum, 1.0);
}
