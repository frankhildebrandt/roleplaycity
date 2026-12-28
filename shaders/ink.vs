#version 330

in vec3 vertexPosition;
in vec2 vertexTexCoord;
in vec4 vertexColor;
uniform mat4 clip;
out vec2 inkUV;
out vec4 inkTint;

// Both raymath projections use [-w, w] depth. SDL GPU clips to [0, w].
void main() {
    gl_Position = clip * vec4(vertexPosition, 1.0);
    inkUV = vertexTexCoord;
    inkTint = vertexColor;
#ifdef RPC_GPU
    gl_Position.z = (gl_Position.z + gl_Position.w) * 0.5;
#endif
}
