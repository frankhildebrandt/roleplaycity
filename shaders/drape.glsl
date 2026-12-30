// The bind vector measures the free part of the cut in quarter millimetres. Rotate it away from
// the moving limb towards gravity, limiting the displacement to the room left inside the opening.
void hangEdge(inout vec3 point, inout vec3 n, mat3 pose, float freedom) {
    vec3 drop = (vertexColor.rgb * 255.0 - vec3(128, 0, 128)) * vec3(0.00025, -0.00025, 0.00025);
    vec3 carried = pose * drop;
    float span = length(drop);
    vec3 down = -normalize(vec3(matModel[0].y, matModel[1].y, matModel[2].y));
    vec2 lag = fabricMotion.xy + fabricMotion.z * vec2(point.z, -point.x);
    vec3 fall = down + 6.0 * vec3(lag.x, 0.0, lag.y);
    vec3 settle = fall * (span / max(0.01, length(fall))) - carried;
    settle *= freedom * min(1.0, 1.2 * span / max(0.0001, length(settle)));
    point += settle;
    n -= carried * (dot(n, settle) / (0.125 * span));
}

struct DrapePose {
    vec3 left, right, hang;
    vec2 heel, tip;
    float heelSide, floor;
};

// Find both leg supports and the higher shoe in pelvis space. The fraction of the print number is the
// height of the shoe's heel. Its tip moves forward under the foot as the arch steepens.
DrapePose drapePose(vec4 rest, mat4 left, mat4 right, float hip) {
    DrapePose pose;
    float drop = hip - rest.y;
    float halfWidth = hip * 0.115;
    pose.left = (left * vec4(-halfWidth, rest.y, -0.024, 1.0)).xyz + vec3(halfWidth, 0, 0);
    pose.right = (right * vec4(halfWidth, rest.y, -0.024, 1.0)).xyz - vec3(halfWidth, 0, 0);
    pose.hang = (joints[0] * vec4(0.0, hip, -0.024, 1.0)).xyz - vec3(0, drop, 0);
    vec4 l = vec4(-0.2 * hip, 0.0, 0.044, 1.0), r = vec4(0.2 * hip, 0.0, 0.044, 1.0);
    float lift = fract(detail.w);
    vec4 heel = vec4(0.0, -lift, -0.25 * lift, 0.0);
    vec2 leftTip = (joints[12] * (l + heel)).yz, rightTip = (joints[20] * (r + heel)).yz;
    l = joints[12] * l;
    r = joints[20] * r;
    pose.floor = min(leftTip.x, rightTip.x) + 0.01;
    pose.heelSide = smoothstep(-0.08, 0.08, r.y + r.z - l.y - l.z);
    pose.heel = mix(l, r, pose.heelSide).yz - pose.hang.yz;
    pose.tip = mix(leftTip, rightTip, pose.heelSide) - pose.hang.yz;
    return pose;
}

#include "skirt.glsl"

// The cloth moves onto the lap as both thighs rise and rests there in a seated pose. The lower heel marks
// the ground, where a long hem comes to rest.
void drape(vec4 rest, inout vec4 point, inout vec3 n) {
    float hip = -vertexTexCoord.x;
    float knee = -vertexTexCoord.y;
    float lift = min(joints[10][1].z, joints[18][1].z);
    float seat = smoothstep(0.30, 0.97, lift);
    if (seat > 0.0) point.xyz = skirtCrease(rest, point.xyz, hip, seat);
    float support = smoothstep(-0.02, 0.18, hip - rest.y);
    if (support <= 0.0) return;
    float bend = 1.0 - smoothstep(knee - 0.11, knee + 0.09, rest.y);
    mat4 left = joints[10] * (1.0 - bend) + joints[11] * bend;
    mat4 right = joints[18] * (1.0 - bend) + joints[19] * bend;
    vec2 radial = vec2(rest.x * 0.65, rest.z + 0.024);
    radial /= max(length(radial), 0.0001);
    vec3 normal = vertexNormal;
    DrapePose pose = drapePose(rest, left, right, hip);
    vec3 target = skirtDrape(rest, pose, hip, radial, normal);
    float edge = 0.0;
    if (seat > 0.0) {
        vec4 panel = rest;
        edge = lapEdge(hip - rest.y, hip - knee);
        float thigh = smoothstep(0.06, 0.21, hip - rest.y) * smoothstep(knee - 0.07, knee + 0.08, rest.y);
        float depth = -panel.z - 0.024;
        float front = 0.108 + 0.045 * smoothstep(0.14, 0.30, abs(rest.x));
        front += mix(0.045, 0.018, smoothstep(0.88, 0.975, hip)) * smoothstep(0.143, 0.218, depth);
        panel.z += thigh * (max(depth - front, 0.0) * 0.86 - max(-depth - 0.12, 0.0) * 0.82);
        float outside = smoothstep(0.10, 0.20, abs(rest.x));
        panel.x *= 1.0 + (0.07 + 0.09 * outside) * thigh * (1.0 - edge);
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
        lap = max(lap, edge * 0.11 * smoothstep(0.06, 0.16, depth));
        target.yz -= seat * lap * vec2(0.097, 0.60);
        normal = mix(normal, mix(mat3(left) * vertexNormal, mat3(right) * vertexNormal, share), seat);
    }
    point.xyz = mix(point.xyz, target, support);
    if (seat > 0.0) point.xyz = mix(point.xyz, skirtLap(rest, point.xyz, hip, knee, seat, edge, normal), seat);
    point.y = max(point.y, pose.floor);
    n = mix(n, normal, support);
}
