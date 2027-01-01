// Tell how far the right thigh is raised onto the left knee. Somebody lying on one side only has one leg above the other.
float skirtCrossing() {
    return smoothstep(0.08, 0.28, joints[10][1].y - joints[18][1].y) * smoothstep(0.3, 0.7, joints[0][1].y);
}

// Both thighs point forward on a seat. A crossing leg points inwards as well.
float skirtSeat() {
    vec3 upper = joints[18][1].xyz;
    return smoothstep(0.30, 0.97, min(joints[10][1].z, mix(upper.z, length(upper.xz), skirtCrossing())));
}

// Keep the panel behind the line from the hip to the raised heel, and behind the toes of the lifted foot
// below it. A steep arch turns the toes further back. A hem above the heel stays clear of the shoe.
float skirtSole(vec2 shift, vec2 tip, float drop, float depth) {
    float above = shift.x - tip.x;
    float share = clamp((drop - shift.x) / max(0.04, drop - tip.x), 0.0, 1.0);
    float room = (0.062 + 0.65 * fract(detail.w)) * (1.0 - smoothstep(0.0, 0.10, above));
    return smoothstep(-0.50, -0.30, above) * max(0.0, share * share * tip.y + room - shift.y - depth);
}

// Let the raised shoe catch the back panel only as the hem reaches it.
vec2 skirtHeel(vec2 shift, DrapePose pose, vec2 offset, float back, float drop) {
    if (back <= 0.0) return shift;
    float kneeDrop = vertexTexCoord.y - vertexTexCoord.x;
    float contact = smoothstep(kneeDrop - 0.105, kneeDrop + 0.055, drop);
    vec2 heel = pose.heel;
    vec2 path = vec2(heel.x - drop, max(0.035, heel.y - 0.043 - max(0.0, offset.y - 0.13) * 0.65));
    float lengthToHeel = max(0.04, length(path));
    float fold = max(0.08, lengthToHeel - 0.86 * max(0.0, offset.y - 0.135));
    float curve = max(0.0, 0.14 - abs(drop - fold));
    vec2 slope = vec2(1.0, 0.0) + path / lengthToHeel;
    vec2 arc = slope * (clamp(drop, 0.0, fold) - 1.82 * curve * curve);
    arc += vec2(slope.y, -slope.x) * min(0.063, offset.y) * smoothstep(0.06, 0.30, drop);
    // A flat sole lets the hem slip down the calf. A raised heel holds more of the fold up.
    arc.x *= mix(0.54, 1.0, smoothstep(0.0, 0.065, fract(detail.w)));
    float hinge = mix(joints[10][1].z - joints[11][1].z, joints[18][1].z - joints[19][1].z, pose.heelSide);
    float loose = smoothstep(0.17, 0.46, hinge) * (1.0 - smoothstep(-0.31, -0.085, heel.x));
    float kick = smoothstep(0.18, 0.42, heel.y) * smoothstep(0.02, 0.44, drop) * (1.0 - 0.63 * loose);
    float side = mix(-offset.x, offset.x, pose.heelSide);
    float reach = smoothstep(0.0, 0.78, back) * smoothstep(-0.31, 0.03, side);
    shift = mix(shift, arc, kick * reach * contact);
    float shoe = 1.0 - smoothstep(0.04, 0.14, shift.x - max(heel.x, pose.tip.x));
    shift.y += max(contact, shoe) * reach * skirtSole(shift, pose.tip, drop, offset.y);
    return shift;
}

// Follow the supporting thigh locally. Loose panels hang vertically until the stride takes up their slack.
// The back panel rises with the trailing thigh and stays behind its knee.
vec3 skirtDrape(vec4 rest, DrapePose pose, float hip, vec2 radial, inout vec3 normal) {
    float drop = hip - rest.y;
    vec3 hang = pose.hang, a = pose.left - hang, b = pose.right - hang;
    vec2 offset = rest.xz + vec2(0, 0.024);
    float below = max(0.0, drop - 0.43 * hip);
    float release = smoothstep(0.0, 0.16, below) * smoothstep(0.0, 0.83, -radial.y);
    a.z += release * below * min(0.0, joints[11][1].z) * 0.52;
    b.z += release * below * min(0.0, joints[19][1].z) * 0.52;
    float span = length((b - a).xz);
    float turn = dot((b - a).xz, radial) + 0.52 * rest.x;
    float width = 0.065 + 0.69 * span;
    vec3 shift = mix(a, b, smoothstep(-width, width, turn));
    float swing = abs(joints[10][1].z - joints[18][1].z);
    float reach = max(joints[10][1].z, joints[18][1].z);
    float travel = max(span, max(0.30 * swing, 0.48 * max(0.0, reach - 0.14)));
    float stride = smoothstep(0.06, 0.35, travel);
    float thigh = 1.0 - smoothstep(0.26, 0.50, drop);
    shift.x = mix(shift.x, 0.5 * (a.x + b.x), smoothstep(-0.02, 0.02, a.x - b.x));
    float clearance = 0.029 * (1.0 - 0.87 * stride);
    float slack = (clearance + max(0.0, length(offset) - (0.211 + 0.043 * thigh * stride))) * smoothstep(0.16, 0.42, drop);
    // Let the moving thigh take up the depth of the cut before pushing the whole panel forward.
    float tension = stride * smoothstep(0.08, 0.23, drop) * thigh;
    slack += tension * clamp(abs(offset.y) - 0.115, 0.0, 0.060);
    shift.z *= max(0.30, 1.0 - slack / max(abs(shift.z), 0.025));
    float front = smoothstep(-0.02, 0.12, -offset.y);
    float lift = front * smoothstep(0.07, 0.25, travel);
    float back = smoothstep(0.0, 0.10, offset.y);
    shift.y = clamp(shift.y, -0.015, 0.14 + 0.04 * back) * (0.53 + 0.27 * front + 0.47 * back);
    shift.y += lift * (0.010 + 0.029 * thigh);
    shift.z -= 0.033 * lift * thigh;
    shift.z += 0.036 * stride * smoothstep(0.0, 0.08, rest.z);
    shift.y -= 0.023 * stride * radial.x * radial.x * smoothstep(0.12, 0.32, drop);
    shift.y += 0.064 * front * smoothstep(0.45, 0.87, reach) * (1.0 - smoothstep(0.11, 0.24, drop));
    float splay = max(joints[11][1].x, -joints[19][1].x);
    float pivot = max(max(abs(joints[10][0].z), abs(joints[18][0].z)), 0.13 + 1.6 * splay);
    float turnOut = smoothstep(0.045, 0.22, pivot);
    float room = 0.004 + 0.019 * smoothstep(0.32, 0.53, drop) + (0.035 - 0.021 * thigh) * turnOut;
    float edge = clamp(rest.x / 0.16, -1.0, 1.0);
    float outward = max(0.0, mix(-a.x, b.x, 0.5 + 0.5 * edge));
    float brace = max(turnOut, smoothstep(0.04, 0.33, min(joints[10][1].z, joints[18][1].z)));
    float rear = smoothstep(-0.02, 0.095, rest.z);
    shift.z += rear * (0.024 * turnOut - 0.51 * min(0.0, shift.z) - 0.08 * (1.0 - thigh) * max(0.0, shift.z - 0.09));

    shift.yz = skirtHeel(shift.yz, pose, offset, radial.y, drop);
    offset.x += (room + (0.008 + 0.019 * brace) * stride + 0.58 * outward) * edge;

    float free = max(0.0, drop - 0.078);
    float angle = fabricMotion.z * free;
    vec2 drift = fabricMotion.xy * free + angle * vec2(offset.y, -offset.x);
    float roomInward = 0.003 + 0.017 * smoothstep(0.216, 0.34, length(offset));
    shift.xz += drift - radial * min(0.0, dot(drift, radial) + roomInward);
    normal.xz += angle * vec2(normal.z, -normal.x);
    normal.y += dot(normal.xz, shift.xz) / max(drop, 0.18);
    return hang + shift + vec3(offset.x, 0.0, offset.y);
}

// As the knee rises above the seat, carry its slope up to the waist and fade it along the lap. The leg on top of
// the other one does not count.
float skirtKneeLift(float drop) {
    float slope = mix(min(joints[10][1].y, joints[18][1].y), joints[10][1].y, skirtCrossing());
    return max(0.0, 0.12 - slope) * max(0.0, 0.25 - drop);
}

// The front crease rides up between the thighs and abdomen when both thighs are raised.
vec3 skirtCrease(vec4 rest, vec3 point, float hip, float seat) {
    float width = length(vec2(0.82 * rest.x, rest.z));
    float belly = smoothstep(0.135, 0.26, width);
    float front = smoothstep(-0.02, 0.18, -rest.z) * (1.0 - smoothstep(0.058, 0.115, hip - rest.y));
    float centre = smoothstep(0.09, 0.21, max(-point.z, 0.275 - abs(rest.x)));
    float lift = max(0.0, hip + 0.119 + 0.054 * belly + skirtKneeLift(0.0) * centre - point.y);
    point.y += seat * front * lift * 0.88;
    point.y -= seat * 0.012 * smoothstep(0.0, 0.05, rest.z) * smoothstep(0.0, 0.04, hip - rest.y);
    return point;
}

// Turn narrow seams around the outside of the knees. Fold the back under the thigh before the calf.
vec3 skirtLap(vec4 rest, vec3 point, float hip, float knee, float seat, inout vec3 normal) {
    float drop = hip - rest.y;
    float bend = smoothstep(0.22, 0.43, drop);
    float side = clamp(rest.x / 0.17, -1.0, 1.0);
    float loose = smoothstep(0.21, 0.38, abs(rest.x));
    float lap = smoothstep(0.0, 0.16, drop) * smoothstep(-0.15, 0.12, rest.y - knee);
    point.x += side * (bend * (0.049 - 0.070 * loose) - 0.049 * loose * lap * smoothstep(0.10, 0.24, drop));
    float back = smoothstep(-0.01, 0.12, rest.z);
    float under = hip - 0.119 - 0.24 * rest.z - 0.091 * drop - max(0.0, knee - rest.y - 0.06) * 0.88;
    point.y = mix(point.y, under, 0.88 * back * smoothstep(0.0, 0.10, drop));
    float settle = max(0.0, min(joints[10][1].y, joints[18][1].y) - 0.20);
    point.z = mix(point.z, -0.28 * hip + 0.34 * rest.z + 0.52 * settle, 0.85 * back * smoothstep(0.15, 0.43, drop));
    point.y -= 0.21 * back * lap * (1.0 - seat);
    float top = smoothstep(0.04, 0.14, -rest.z) * lap;
    float peak = clamp((abs(point.x) - 0.117) / 0.13, -1.0, 1.0);
    float ridge = smoothstep(0.155, 0.195, -rest.z - 0.26 * abs(rest.x));
    point.y += top * (0.007 - 0.018 * peak * peak + skirtKneeLift(drop) * ridge);
    normal.x += top * 0.26 * peak * side * normal.y;
    return point;
}

// Rest the cloth on both thighs. It keeps the shape measured for this body and moves with the leg below it.
// Past the knee a long skirt falls freely again. Crossed legs hold it between them all the way down.
vec3 skirtRest(vec4 rest, mat4 left, mat4 right, vec3 point, float hip, float knee, float seat, inout vec3 normal) {
    float crossing = skirtCrossing();
    float hold = seat * smoothstep(0.02, 0.13, hip - rest.y);
    hold *= max(crossing, smoothstep(-0.16, -0.02, rest.y - knee));
    vec4 lap = vec4(rest.xyz + deltaA.xyz, 1.0);
    vec3 facing = vertexNormal + normalA;
    float share = smoothstep(-0.04, 0.04, lap.x);
    vec3 laid = mix((left * lap).xyz, (right * lap).xyz, share);
    vec3 turned = mix(mat3(left) * facing, mat3(right) * facing, share);
    if (crossing > 0.0) {
        vec4 upper = vec4(rest.xyz + deltaB.xyz, 1.0), lower = vec4(rest.xyz + deltaC.xyz, 1.0);
        laid = mix(laid, mix((left * lower).xyz, (right * upper).xyz, deltaD.x), crossing);
        turned = mix(turned, mix(mat3(left) * (vertexNormal + normalC), mat3(right) * (vertexNormal + normalB), deltaD.x),
                     crossing);
    }
    normal = mix(normal, turned, hold);
    return mix(point, laid, hold);
}
