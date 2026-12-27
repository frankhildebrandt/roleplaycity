#version 330

#include "projection.glsl"
out vec2 fragTexCoord;

// A far-plane triangle also clears a scissored lamp tile with depth.fs and ALWAYS.
void main() {
    vec2 corner = vec2(gl_VertexID & 1, gl_VertexID >> 1);
    fragTexCoord = corner * 2.0;
    gl_Position = clipPosition(vec4(corner * 4.0 - 1.0, 1.0, 1.0));
}
