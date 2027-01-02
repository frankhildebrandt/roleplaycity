#version 330

in vec3 vertexPosition;
in vec3 vertexNormal;
in vec4 vertexColor;
in vec2 vertexTexCoord;
in vec2 vertexTexCoord2;
in vec4 vertexBoneIndices;
in vec4 vertexBoneWeights;
layout(location = 9) in vec4 deltaA;
layout(location = 10) in vec4 deltaB;
layout(location = 11) in vec4 deltaC;
layout(location = 12) in vec4 deltaD;
layout(location = 13) in vec3 normalA;
layout(location = 14) in vec3 normalB;
layout(location = 15) in vec3 normalC;
layout(location = 6) in vec3 normalD;
#include "frame.glsl"
#ifdef RPC_GPU
// Placement changes per attachment. All parts of one actor share the following joint palette.
layout(std140) uniform Placement {
    vec3 fabricMotion;
    int surface;
    vec4 detail;
    mat4 matModel;
    mat4 formerModel;
};
// The same palette as below, but of the last frame.
layout(std140) uniform Former {
    vec4 formerBlend;
    mat4 formerJoints[56];
};
out vec3 former;
#else
uniform vec3 fabricMotion;
uniform int surface;
uniform vec4 detail;
uniform mat4 matModel;
#endif
uniform vec4 blend;
uniform mat4 joints[56];
out vec3 offset;
out vec3 normal;
out vec4 tint;
out vec2 uv;
out vec2 secondary;
out vec3 fiber;
out vec3 rest;

#include "drape.glsl"

// The free panels of a skirt use the first morph for their seated shape.
bool skirted() {
    return surface == 15 && vertexTexCoord.x < -0.75;
}
#include "jacket.glsl"

// The face and the joints explain nearly all of the motion. Folds that a skirt or a jacket added stay as they are.
vec3 formerPosition(vec3 rested, vec3 folded, ivec4 bone) {
#ifdef RPC_GPU
    if (surface == 0) return vec3(formerModel * vec4(rested, 1.0));
    vec4 shape = formerBlend - blend;
    if (!skirted()) rested += deltaA.xyz * shape.x + deltaB.xyz * shape.y + deltaC.xyz * shape.z + deltaD.xyz * shape.w;
    mat4 pose = formerJoints[bone.x] * vertexBoneWeights.x + formerJoints[bone.y] * vertexBoneWeights.y
              + formerJoints[bone.z] * vertexBoneWeights.z + formerJoints[bone.w] * vertexBoneWeights.w;
    return vec3(formerModel * vec4(vec3(pose * vec4(rested, 1.0)) + folded, 1.0));
#else
    return vec3(0.0);
#endif
}

// Body hair stores the direction of each tuft on an octahedron.
vec3 tuftDirection(vec2 p) {
    vec3 n = vec3(p, 1.0 - abs(p.x) - abs(p.y));
    if (n.z < 0.0) n.xy = (1.0 - abs(n.yx)) * vec2(n.x < 0.0 ? -1.0 : 1.0, n.y < 0.0 ? -1.0 : 1.0);
    return normalize(n);
}

// Both edges of a tuft lie on its middle line. Move them apart square to the view.
void spreadTuft() {
    vec3 across = cross(fiber, offset);
    across *= uv.x * length(matModel[0].xyz) / max(length(across), 0.00001);
    offset += across;
#ifdef RPC_GPU
    former += across;
#endif
    uv.x = uv.x < 0.0 ? -1.0 : 1.0;
    secondary = vec2(1.0);
}

// Rigid props use the joint matrix of the hand or head and skip the morphs and bones.
void main() {
    bool underNet = surface == 1 && detail.w < 0.0;
    // Bare skin with a dark red accent ends behind underwear. The accent holds the height of its seam to the upper body.
    bool held = surface == 1 && detail.x > 0.0 && detail.yz == vec2(0.0) && abs(vertexPosition.x) < 0.28;
    vec4 point = vec4(vertexPosition, 1.0);
    vec3 n = vertexNormal;
    fiber = vec3(0);
    tint = vertexColor;
    vec3 rested = vertexPosition, folded = vec3(0.0);
    if (surface != 0) {
        if (!skirted()) {
            point.xyz += deltaA.xyz * blend.x + deltaB.xyz * blend.y + deltaC.xyz * blend.z + deltaD.xyz * blend.w;
            n += normalA * blend.x + normalB * blend.y + normalC * blend.z + normalD * blend.w;
        }
        // Align both upper lash strips in the atlas and curl only the tips with the blink.
        int coat = surface == 6 ? int(detail.w) : 0;
        if (coat == 3 || coat > 127) {
            vec2 lash = vertexTexCoord;
            if (vertexPosition.x < 0.0) lash += vec2(0.00435, -0.27011);
            float x = lash.x - 0.36;
            float tip = 1.0 - smoothstep(0.035, 0.155, lash.y - 1.13 * x * x);
            point.xyz += tip * (coat > 127 ? 0.7 * float(coat >> 7) : 1.0) * vec3(0.0012 * sign(vertexPosition.x), mix(0.0025, -0.0015, blend.x), -0.0016);
        }
        // The extra tattoo surface fills net openings behind the recessed waist of a garment. At -128 its mesh already fits.
        if (underNet && (-int(detail.w) & 255) == 64 && abs(point.x) < 0.28) {
            float waist = 1.0 - smoothstep(0.06, 0.21, abs(point.y - 0.98));
            point.xz -= 0.14 * waist * (point.xz + vec2(0.0, 0.026));
        }
        ivec4 bone = ivec4(vertexBoneIndices);
        mat4 pose = joints[bone.x] * vertexBoneWeights.x + joints[bone.y] * vertexBoneWeights.y
                  + joints[bone.z] * vertexBoneWeights.z + joints[bone.w] * vertexBoneWeights.w;
        mat4 plain = pose;
        float grip = 0.0;
        if (surface == 15 && abs(detail.y) > 1.0) grip = fastenJacket(point, n, pose, bone);
        vec4 original = point;
        rested = point.xyz;
        point = pose * point;
        n = mat3(pose) * n;
        if (skirted()) drape(original, point, n);
        if ((surface == 15 || surface == 4) && vertexColor.g > 0.0 && vertexColor.g < 1.0)
            hangEdge(point.xyz, n, mat3(pose), 1.0 - grip);
        folded = point.xyz - vec3(plain * original);
        if (surface == 2 || surface == 8) {
            fiber = mat3(matModel) * mat3(pose) * (vertexColor.xyz * 2.0 - 1.0);
            tint.a = min(1.0, length(vertexColor.xyz * 2.0 - 1.0));
        }
        if (surface == 19) fiber = normalize(mat3(matModel) * mat3(pose) * tuftDirection(vertexTexCoord2));
    }
    rest = vertexPosition;
    offset = vec3(matModel * point);
    normal = mat3(matModel) * n;
#ifdef RPC_GPU
    former = tracking > 0.0 ? formerPosition(rested, folded, ivec4(vertexBoneIndices)) : offset;
#endif
    uv = vertexTexCoord;
    secondary = vertexTexCoord2;
    if (surface == 19) spreadTuft();
    gl_Position = clipPosition(viewProjection * vec4(offset, 1.0));
    // Keep the open cloth in front of the underwear and both in front of the tattoo surface, without shifting its UVs.
    // A bare waist returns to the surface before it meets the upper body.
    bool stitched = surface == 15 && detail.xyz == vec3(1.0, 0.0, 0.0);
    if ((underNet || stitched || held) && pass != 1) {
        float seam = held ? 2.0 * detail.x : 9.0;
        float depth = stitched ? 0.020 : 0.026 * (1.0 - smoothstep(seam - 0.030, seam, vertexPosition.y));
        if (held && detail.x == 1.0) depth *= smoothstep(1.02, 1.10, vertexPosition.y);
        vec4 behind = viewProjection * vec4(offset + depth * normalize(offset), 1.0);
        gl_Position.z = behind.z * gl_Position.w / behind.w;
    }
    gl_ClipDistance[0] = mirrorDistance(offset);
}
