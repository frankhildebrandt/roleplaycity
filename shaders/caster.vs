#version 330

in vec3 vertexPosition;
in vec4 vertexColor;
#include "frame.glsl"
#include "placement.glsl"
out vec3 offset;
out vec4 tint;

// Cover uses height and the material tag. Depth passes need only the clip position.
// The moving sea would shade its own troughs and clear panes let the light through, so both cast no shadow at all.
void main() {
    offset = placedPosition();
    tint = vertexColor;
    gl_Position = clipPosition(viewProjection * vec4(offset, 1.0));
    int tag = surface == 0 ? int(vertexColor.a * 255.0 + 0.5) : 0;
    if (tag == 0x07 || tag == 0x3e) gl_Position = vec4(2.0, 2.0, 2.0, 1.0);
    gl_ClipDistance[0] = 1.0;
}
