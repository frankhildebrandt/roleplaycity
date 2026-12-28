#version 330

#include "tone.glsl"
in vec2 fragTexCoord;
out vec4 finalColor;
uniform vec4 upper;
uniform vec4 lower;
uniform float linearTarget;

void main() {
    vec4 color = mix(lower, upper, fragTexCoord.y);
    finalColor = linearTarget > 0.0 ? vec4(undisplay(color.rgb), color.a) : color;
}
