#version 330

in vec3 vertexPosition;
in vec2 vertexTexCoord;
in vec4 vertexColor;
uniform mat4 clip;
out vec2 inkUV;
out vec4 inkTint;

// HUD geometry uses z=0. Scene geometry shares the camera's reversed depth.
void main() {
    gl_Position = clip * vec4(vertexPosition, 1.0);
    inkUV = vertexTexCoord;
    inkTint = vertexColor;
}
