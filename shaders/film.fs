#version 330

#include "projection.glsl"
#include "tone.glsl"
in vec2 fragTexCoord;
out vec4 finalColor;
uniform sampler2D scene;

// Develop the light of the scene into display values. The lens and the edges follow in post.fs.
void main() {
    vec3 light = textureLod(scene, renderUV(fragTexCoord), 0.0).rgb;
    finalColor = vec4(display(light), 1.0);
}
