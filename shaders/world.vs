#version 330

in vec3 vertexPosition;
in vec3 vertexNormal;
in vec4 vertexColor;
in vec2 vertexTexCoord;
in vec4 vertexBoneIndices;
in vec4 vertexBoneWeights;
layout(location = 9) in vec3 deltaA;
layout(location = 10) in vec3 deltaB;
uniform vec2 blend;
uniform mat4 joints[32];
uniform int surface;
uniform mat4 mvp;
uniform mat4 matModel;
uniform mat4 lightMatrix;
out vec3 position;
out vec3 normal;
out vec4 tint;
out vec3 shadow;
out vec2 uv;
out float height;

void main() {
    vec4 point = vec4(vertexPosition, 1.0);
    vec3 n = vertexNormal;
    if (surface != 0) {
        point.xyz += deltaA * blend.x + deltaB * blend.y;
        ivec4 bone = ivec4(vertexBoneIndices);
        mat4 pose = joints[bone.x] * vertexBoneWeights.x + joints[bone.y] * vertexBoneWeights.y
                  + joints[bone.z] * vertexBoneWeights.z + joints[bone.w] * vertexBoneWeights.w;
        point = pose * point;
        n = mat3(pose) * n;
    }
    position = vec3(matModel * point);
    normal = mat3(matModel) * n;
    uv = vertexTexCoord;
    height = vertexPosition.y;
    tint = vertexColor;
    shadow = (lightMatrix * vec4(position, 1.0)).xyz * 0.5 + 0.5;
    gl_Position = mvp * point;
}
