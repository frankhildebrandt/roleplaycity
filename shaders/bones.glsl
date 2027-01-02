// Lean skin shows what lies below it. The mesh is too coarse for the collarbones, the pit between them and the two neck
// muscles, so they are a relief in the bind pose. All lengths are in metres from the inner end of the collarbones.
float bell(float d, float width) {
    d /= width;
    return exp(-d * d);
}

float throat(vec3 p, float scale) {
    p.x = abs(p.x);
    p /= scale;
    // The bone starts as a knob beside the pit, swings down a little and rises towards the shoulder.
    float along = p.x - 0.018;
    float line = 0.001 + 0.13 * along - 0.0045 * sin(48.0 * along);
    float bone = smoothstep(-0.008, 0.006, along) * (1.0 - smoothstep(0.095, 0.150, along));
    float d = p.y - line;
    float height = 0.0050 * bone * bell(d, 0.0085) + 0.0016 * bell(length(vec2(along - 0.004, d)), 0.011);
    height -= 0.0030 * smoothstep(-0.015, 0.050, along) * bone * bell(d + 0.022, 0.016);
    height -= 0.0062 * smoothstep(0.018, 0.045, along) * bone * bell(d - 0.024, 0.016);
    height -= 0.0055 * bell(length(vec2(p.x, 0.8 * (p.y - 0.010))), 0.013);
    // From the pit to behind the ear. Its lower end is a thin tendon.
    const vec3 root = vec3(0.016, 0.006, -0.089), way = vec3(0.050, 0.150, 0.083);
    float t = dot(p - root, way) / dot(way, way);
    float cord = length(p - root - clamp(t, 0.0, 1.0) * way);
    height += 0.0046 * smoothstep(-0.02, 0.10, t) * (1.0 - smoothstep(0.60, 1.0, t)) * bell(cord, mix(0.009, 0.015, t));
    return height;
}

void showBones(inout vec3 base, inout vec3 n) {
    if (surface != 1) return;
    int code = abs(int(detail.w)) >> 20;
    if (code == 0) return;
    bool man = (code & 8) != 0;
    vec3 p = rest - vec3(0.0, man ? 1.484 : 1.370, 0.0);
    float front = 1.0 - smoothstep(-0.030, 0.010, p.z);
    if (front == 0.0 || p.y < -0.075 || p.y > 0.170) return;
    float near = front * (1.0 - smoothstep(6.0, 10.0, length(offset))) * float(code & 7) / 7.0;
    if (near == 0.0) return;
    float scale = man ? 1.09 : 1.0;
    float here = throat(p, scale);
    n = sloped(n, near * scale * vec2(throat(p + dFdx(rest), scale) - here, throat(p + dFdy(rest), scale) - here));
    // The hollows receive less light from the sky.
    base *= 1.0 - near * clamp(-55.0 * here, 0.0, 0.34) * vec3(0.80, 1.0, 1.0);
}
