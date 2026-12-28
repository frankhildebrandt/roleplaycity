struct DrapePose {
    vec3 left, right, hang;
    vec2 heel;
    float heelSide;
};

// Both garments use the same leg supports and the higher shoe in pelvis space.
DrapePose drapePose(vec4 rest, mat4 left, mat4 right, float hip) {
    DrapePose pose;
    float drop = hip - rest.y;
    float halfWidth = hip * 0.115;
    pose.left = (left * vec4(-halfWidth, rest.y, -0.024, 1.0)).xyz + vec3(halfWidth, 0, 0);
    pose.right = (right * vec4(halfWidth, rest.y, -0.024, 1.0)).xyz - vec3(halfWidth, 0, 0);
    pose.hang = (joints[0] * vec4(0.0, hip, -0.024, 1.0)).xyz - vec3(0, drop, 0);
    vec2 l = (joints[12] * vec4(-0.2 * hip, 0.0, 0.044, 1.0)).yz;
    vec2 r = (joints[20] * vec4( 0.2 * hip, 0.0, 0.044, 1.0)).yz;
    pose.heelSide = smoothstep(-0.08, 0.08, r.x + r.y - l.x - l.y);
    pose.heel = mix(l, r, pose.heelSide) - pose.hang.yz;
    return pose;
}

#include "skirt.glsl"

// Shift the loose hem only as far as the legs exhaust its slack. The waistband stays skinned.
vec3 freeDrape(vec4 rest, DrapePose pose, float hip, vec2 radial) {
    float drop = hip - rest.y;
    vec3 a = pose.left, b = pose.right, hang = pose.hang;
    float span = length((b - a).xz);
    float turn = dot((b - a).xz, radial) + 0.30 * rest.x;
    float width = 0.09 + 0.8 * span;
    vec3 shift = mix(a, b, smoothstep(-width, width, turn)) - hang;
    float thigh = smoothstep(0.06, 0.32, span) * (1.0 - smoothstep(0.23, 0.38, drop));
    vec3 offset = vec3(rest.x * (1.0 + 0.10 * thigh), 0.0, rest.z + 0.024);
    float belowKnee = smoothstep(0.23, 0.52, drop);
    float slack = max(0.0, length(offset.xz) - (0.18 - 0.055 * belowKnee + 0.09 * thigh));
    shift.xz *= max(0.28, 1.0 - slack / max(length(shift.xz), 0.025));
    float front = smoothstep(-0.02, 0.12, -offset.z);
    float lift = (0.027 * smoothstep(0.04, 0.25, span) + 0.024 * thigh) * front;
    shift.y = clamp(shift.y, -0.02, 0.12) * 0.47 + 0.020 * smoothstep(0.10, 0.40, length(shift.xz)) + lift;

    // A raised thigh carries the front panel from just below the belt.
    float swing = max(joints[10][1].z, joints[18][1].z);
    float travel = max(swing, -min(joints[11][1].z, joints[19][1].z));
    float lead = front * smoothstep(-0.24, 0.012, (joints[18][1].z - joints[10][1].z) * rest.x);
    float spread = smoothstep(0.16, 0.44, travel) * (1.0 - smoothstep(0.39, 0.685, drop));
    shift.y += smoothstep(0.45, 0.87, swing) * lead * (0.032 + 0.057 * smoothstep(0.11, 0.23, -offset.z))
            * (1.0 - smoothstep(0.11, 0.24, drop));
    shift.z -= 0.045 * lead * spread;
    offset.x += 0.046 * spread * smoothstep(0.025, 0.172, drop) * clamp(rest.x / 0.16, -1.0, 1.0)
             * (1.0 - 0.68 * smoothstep(0.278, 0.412, length(offset.xz)));

    // The hem follows the higher shoe at the back. Let the remaining length fall behind it.
    vec2 heel = pose.heel;
    float kick = smoothstep(0.08, 0.21, heel.y);
    vec2 path = vec2(heel.x - drop + 0.012, max(0.035, heel.y - 0.069));
    float reach = max(0.04, length(path));
    float fold = max(0.08, reach - 0.86 * max(0.0, offset.z - 0.135));
    float curve = max(0.0, 0.140 - abs(drop - fold));
    vec2 arc = (vec2(0.92, 0.0) + path / reach) * (clamp(drop, 0.0, fold) - 1.82 * curve * curve);
    shift.yz = mix(shift.yz, arc, kick * smoothstep(-0.03, 0.7, radial.y));
    return hang + shift + offset;
}

// In a seated pose the cloth rests on the lap instead of hanging from the pelvis.
void drape(vec4 rest, inout vec4 point, inout vec3 n) {
    float hip = -vertexTexCoord.x;
    float knee = abs(vertexTexCoord.y);
    float lift = min(joints[10][1].z, joints[18][1].z);
    float seat = vertexTexCoord.y < 0.0 ? smoothstep(0.65, 0.97, lift) : smoothstep(0.38, 0.79, lift);
    if (vertexTexCoord.y < 0.0 && seat > 0.0)
        point.xyz = skirtCrease(rest, point.xyz, hip, seat);
    float support = smoothstep(-0.02, 0.18, hip - rest.y);
    if (support <= 0.0) return;
    float bend = 1.0 - smoothstep(knee - 0.11, knee + 0.09, rest.y);
    mat4 left = joints[10] * (1.0 - bend) + joints[11] * bend;
    mat4 right = joints[18] * (1.0 - bend) + joints[19] * bend;
    vec2 radial = vec2(rest.x * 0.65, rest.z + 0.024);
    radial /= max(length(radial), 0.0001);
    vec3 normal = vertexNormal;
    DrapePose pose = drapePose(rest, left, right, hip);
    vec3 target = vertexTexCoord.y < 0.0 ? skirtDrape(rest, pose, hip, radial, normal)
                                        : freeDrape(rest, pose, hip, radial);
    if (seat > 0.0) {
        vec4 panel = rest;
        float thigh = smoothstep(0.06, 0.21, hip - rest.y) * smoothstep(knee - 0.07, knee + 0.08, rest.y);
        float depth = -panel.z - 0.024;
        float front = 0.135 + 0.03 * smoothstep(0.17, 0.34, abs(rest.x));
        front += mix(0.045, 0.018, smoothstep(0.88, 0.975, hip)) * smoothstep(0.143, 0.218, depth);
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
        // Carry the upper front over the abdomen, fading the extra reach toward the knees.
        float lap = smoothstep(0.15, 0.239, depth) * max(0.0, rest.y - hip + 0.46);
        target.yz -= seat * lap * vec2(0.097, 0.60);
        normal = mix(normal, mix(mat3(left) * vertexNormal, mat3(right) * vertexNormal, share), seat);
    }
    point.xyz = mix(point.xyz, target, support);
    if (vertexTexCoord.y < 0.0 && seat > 0.0)
        point.xyz = mix(point.xyz, skirtLap(rest, point.xyz, hip, knee, seat, normal), seat);
    n = mix(n, normal, support);
}
