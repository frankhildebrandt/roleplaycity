#version 330

in vec3 vertexPosition;
in vec4 vertexColor;
#include "frame.glsl"
#include "placement.glsl"
out vec3 offset;
out vec4 tint;

// Cover uses height and the material tag. Depth passes need only the clip position.
void main() {
    offset = placedPosition();
    tint = vertexColor;
    gl_Position = clipPosition(viewProjection * vec4(offset, 1.0));
    gl_ClipDistance[0] = 1.0;
}
