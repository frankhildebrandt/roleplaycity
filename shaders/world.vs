#version 330

in vec3 vertexPosition;
in vec3 vertexNormal;
in vec4 vertexColor;
in vec2 vertexTexCoord;
in vec2 vertexTexCoord2;
in vec4 vertexBoneIndices;
in vec4 vertexBoneWeights;
// A static mesh uses the four morph slots as an instance matrix instead.
layout(location = 9) in vec4 deltaA;
layout(location = 10) in vec4 deltaB;
layout(location = 11) in vec4 deltaC;
layout(location = 12) in vec4 deltaD;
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
out vec3 fiber;
out vec3 rest;

#include "beard.glsl"

uniform vec4 detail;

void main() {
    vec4 point = vec4(vertexPosition, 1.0);
    vec3 n = vertexNormal;
    fiber = vec3(0);
    if (surface == 12) {
        mat4 instance = mat4(deltaA, deltaB, deltaC, deltaD);
        point = instance * point;
        n = mat3(instance) * n;
    } else if (surface != 0) {
        point.xyz += deltaA.xyz * blend.x + deltaB.xyz * blend.y + deltaC.xyz * blend.z + deltaD.xyz * blend.w;
        n += normalA * blend.x + normalB * blend.y + normalC * blend.z + normalD * blend.w;
        if (surface == 11) {
            float cover = beardCoverage(detail.w, vertexColor.rg, vertexPosition.x);
            float chin = 1.0 - smoothstep(0.006, 0.068, abs(vertexPosition.x));
            float growth = detail.w == 5.0 ? 0.003 : 0.010;
            float jaw = growth * chin * vertexColor.r;
            point.xyz += (normalize(n) * (0.0025 + 0.56 * jaw) - vec3(0, jaw, 0)) * cover;
        }
        ivec4 bone = ivec4(vertexBoneIndices);
        mat4 pose = joints[bone.x] * vertexBoneWeights.x + joints[bone.y] * vertexBoneWeights.y
                  + joints[bone.z] * vertexBoneWeights.z + joints[bone.w] * vertexBoneWeights.w;
        point = pose * point;
        n = mat3(pose) * n;
        if (surface == 2 || surface == 8 || surface == 10)
            fiber = mat3(matModel) * mat3(pose) * (vertexColor.xyz * 2.0 - 1.0);
    }
    rest = vertexPosition;
    position = surface == 12 ? point.xyz : vec3(matModel * point);
    normal = surface == 12 ? n : mat3(matModel) * n;
    uv = vertexTexCoord;
    secondary = vertexTexCoord2;
    tint = vertexColor;
    shadow = (lightMatrix * vec4(position, 1.0)).xyz * 0.5 + 0.5;
    gl_Position = mvp * point;
}
