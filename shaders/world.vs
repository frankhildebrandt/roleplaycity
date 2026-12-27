#version 330

in vec3 vertexPosition;
in vec3 vertexNormal;
in vec4 vertexColor;
uniform mat4 mvp;
uniform mat4 matModel;
uniform mat4 lightMatrix;
out vec3 position;
out vec3 normal;
out vec4 tint;
out vec3 shadow;

void main() {
    position = vec3(matModel * vec4(vertexPosition, 1.0));
    normal = mat3(matModel) * vertexNormal;
    tint = vertexColor;
    shadow = (lightMatrix * vec4(position, 1.0)).xyz * 0.5 + 0.5;
    gl_Position = mvp * vec4(vertexPosition, 1.0);
}
