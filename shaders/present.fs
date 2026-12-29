#version 330

#include "projection.glsl"
in vec2 fragTexCoord;
out vec4 finalColor;        // linear light, menus stay at or below white
uniform sampler2D canvas;   // display values, alpha falls from 1 to 0 for light beyond white
uniform float white;        // what the display calls the white of an ordinary picture
uniform float reach;        // doublings above white for alpha 0

vec3 decoded(vec3 color) {
    return mix(color / 12.92, pow((color + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), color));
}

void main() {
    vec4 shown = textureLod(canvas, renderUV(fragTexCoord), 0.0);
    finalColor = vec4(decoded(shown.rgb) * white * exp2(reach * (1.0 - shown.a)), 1.0);
}
