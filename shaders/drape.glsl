// Shift the loose hem only as far as the legs exhaust its slack. The waistband stays skinned.
vec3 freeDrape(vec4 rest, mat4 left, mat4 right, float hip, vec2 radial) {
    float drop = hip - rest.y;
    float halfWidth = hip * 0.115;
    vec3 a = (left * vec4(-halfWidth, rest.y, -0.024, 1.0)).xyz + vec3(halfWidth, 0, 0);
    vec3 b = (right * vec4(halfWidth, rest.y, -0.024, 1.0)).xyz - vec3(halfWidth, 0, 0);
    vec3 hang = (joints[0] * vec4(0.0, hip, -0.024, 1.0)).xyz - vec3(0, drop, 0);
    float span = length((b - a).xz);
    float turn = dot((b - a).xz, radial) + 0.30 * rest.x;
    float width = 0.09 + 0.8 * span;
    vec3 shift = mix(a, b, smoothstep(-width, width, turn)) - hang;
    float thigh = smoothstep(0.06, 0.32, span) * (1.0 - smoothstep(0.23, 0.38, drop));
    vec3 offset = vec3(rest.x * (1.0 + 0.22 * thigh), 0.0, rest.z + 0.024);
    float belowKnee = smoothstep(0.23, 0.52, drop);
    float slack = max(0.0, length(offset.xz) - (0.18 - 0.055 * belowKnee + 0.09 * thigh));
    shift.xz *= max(0.28, 1.0 - slack / max(length(shift.xz), 0.025));
    float lift = (0.027 * smoothstep(0.04, 0.25, span) + 0.036 * thigh) * smoothstep(-0.02, 0.12, -offset.z);
    shift.y = clamp(shift.y, -0.02, 0.13) * 0.74 + 0.039 * smoothstep(0.10, 0.40, length(shift.xz)) + lift;
    return hang + shift + offset;
}

// In a seated pose the cloth rests on the lap instead of hanging from the pelvis.
void drape(vec4 rest, inout vec4 point, inout vec3 n) {
    float hip = -vertexTexCoord.x;
    float knee = vertexTexCoord.y;
    float support = smoothstep(-0.02, 0.18, hip - rest.y);
    if (support <= 0.0) return;
    float bend = 1.0 - smoothstep(knee - 0.11, knee + 0.09, rest.y);
    mat4 left = joints[10] * (1.0 - bend) + joints[11] * bend;
    mat4 right = joints[18] * (1.0 - bend) + joints[19] * bend;
    vec2 radial = vec2(rest.x * 0.65, rest.z + 0.024);
    radial /= max(length(radial), 0.0001);
    vec3 target = freeDrape(rest, left, right, hip, radial);
    vec3 normal = vertexNormal;
    float seat = smoothstep(0.38, 0.79, min(joints[10][1].z, joints[18][1].z));
    if (seat > 0.0) {
        vec4 panel = rest;
        float thigh = smoothstep(0.06, 0.21, hip - rest.y) * smoothstep(knee - 0.07, knee + 0.08, rest.y);
        float depth = -panel.z - 0.024;
        float front = 0.135 + 0.03 * smoothstep(0.17, 0.34, abs(rest.x));
        panel.z += thigh * (max(depth - front, 0.0) * 0.86 - max(-depth - 0.12, 0.0) * 0.82);
        float outside = smoothstep(0.10, 0.20, abs(rest.x));
        panel.x *= 1.0 + (0.07 + 0.09 * outside) * thigh;
        float train = smoothstep(0.02, 0.19, panel.z) * smoothstep(0.00, 0.19, knee - rest.y);
        panel.z -= train * 0.08;
        vec3 a = (left * panel).xyz;
        vec3 b = (right * panel).xyz;
        vec3 outward = mat3(left + right) * vec3(radial.x, 0.0, radial.y);
        float side = dot(b - a, outward) / max(length(outward), 0.0001) + rest.x * 0.40;
        float share = smoothstep(-0.13, 0.13, side);
        target = mix(target, mix(a, b, share), seat);
        normal = mix(normal, mix(mat3(left) * vertexNormal, mat3(right) * vertexNormal, share), seat);
    }
    point.xyz = mix(point.xyz, target, support);
    n = mix(n, normal, support);
}
