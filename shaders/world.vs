#version 330

in vec3 vertexPosition;
in vec3 vertexNormal;
in vec4 vertexColor;
in vec2 vertexTexCoord;
in vec2 vertexTexCoord2;
in vec4 vertexBoneIndices;
in vec4 vertexBoneWeights;
layout(location = 9) in vec3 deltaA;
layout(location = 10) in vec3 deltaB;
layout(location = 11) in vec3 deltaC;
layout(location = 12) in vec3 deltaD;
layout(location = 13) in vec3 normalA;
layout(location = 14) in vec3 normalB;
layout(location = 15) in vec3 normalC;
layout(location = 6) in vec3 normalD;
uniform vec4 blend;
uniform mat4 joints[56];
uniform int surface;
uniform mat4 mvp;
uniform mat4 matModel;
uniform mat4 lightMatrix;
out vec3 position;
out vec3 normal;
out vec4 tint;
out vec3 shadow;
out vec2 uv;
out vec2 secondary;
out float height;
out vec3 fiber;
out vec3 rest;

void main() {
    vec4 point = vec4(vertexPosition, 1.0);
    vec3 n = vertexNormal;
    fiber = vec3(0);
    if (surface != 0) {
        point.xyz += deltaA * blend.x + deltaB * blend.y + deltaC * blend.z + deltaD * blend.w;
        n += normalA * blend.x + normalB * blend.y + normalC * blend.z + normalD * blend.w;
        ivec4 bone = ivec4(vertexBoneIndices);
        mat4 pose = joints[bone.x] * vertexBoneWeights.x + joints[bone.y] * vertexBoneWeights.y
                  + joints[bone.z] * vertexBoneWeights.z + joints[bone.w] * vertexBoneWeights.w;
        point = pose * point;
        n = mat3(pose) * n;
        if (surface == 2 || surface == 8 || surface == 10)
            fiber = mat3(matModel) * mat3(pose) * (vertexColor.xyz * 2.0 - 1.0);
    }
    rest = vertexPosition;
    position = vec3(matModel * point);
    normal = mat3(matModel) * n;
    uv = vertexTexCoord;
    secondary = vertexTexCoord2;
    height = vertexPosition.y;
    tint = vertexColor;
    shadow = (lightMatrix * vec4(position, 1.0)).xyz * 0.5 + 0.5;
    gl_Position = mvp * point;
}
