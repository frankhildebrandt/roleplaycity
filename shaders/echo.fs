#version 330

#include "projection.glsl"
#include "view_depth.glsl"
in vec2 fragTexCoord;
out vec4 finalColor;
uniform sampler2D scene;
uniform sampler2D depthMap;
uniform vec2 depthScale;

// The next frame looks up its mirror images here. A glint must not fill a whole window.
const float brightest = 24.0;

// Shrink the light of the scene to half its size and keep the distance of one of the four points.
void main() {
    float raw = texelFetch(depthMap, 2 * ivec2(gl_FragCoord.xy), 0).r;
    vec3 light = textureLod(scene, renderUV(fragTexCoord), 0.0).rgb;
    finalColor = vec4(min(light, vec3(brightest)), min(viewDepth(raw, depthScale.x, depthScale.y), 60000.0));
}
