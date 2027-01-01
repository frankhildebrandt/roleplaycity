#version 330

#include "view_depth.glsl"
out vec4 finalColor;        // metres along the view axis
uniform sampler2D depthMap;
uniform vec2 place;         // in the picture, from its upper left corner
uniform vec2 depthScale;

// Ask for the distance of a single point.
void main() {
    finalColor = vec4(viewDepth(textureLod(depthMap, place, 0.0).r, depthScale.x, depthScale.y));
}
