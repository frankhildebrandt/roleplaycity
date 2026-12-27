#version 450

in vec3 vertexPosition;
in vec2 vertexTexCoord;
in vec4 vertexColor;
uniform mat4 clip;
out vec2 inkUV;
out vec4 inkTint;

// Both raymath projections use [-w, w] depth. SDL GPU clips to [0, w].
void main() {
    gl_Position = clip * vec4(vertexPosition, 1.0);
    gl_Position.z = 0.5 * (gl_Position.z + gl_Position.w);
    inkUV = vertexTexCoord;
    inkTint = vertexColor;
}
