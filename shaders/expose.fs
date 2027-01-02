#version 330

#include "projection.glsl"
#include "tone.glsl"
#include "beyond_white.glsl"
in vec2 fragTexCoord;
out vec4 finalColor;        // light, and the share of this frame in the whole exposure
uniform sampler2D picture;
uniform float share;

const float lampGain = 7.0; // the same as in bokeh_split.fs, so that lamps leave trails as bright as their discs

// One moment of an exposure. Display values would wash lamps out as soon as they move or blur.
void main() {
    vec3 color = textureLod(picture, renderUV(fragTexCoord), 0.0).rgb;
    finalColor = vec4(undisplay(color) * (1.0 + lampGain * beyondWhite(color)), share);
}
