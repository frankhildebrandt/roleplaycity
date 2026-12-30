// The detail channels carry progress and the absolute heights of the two ends.
// Negative progress marks a lining. Signed heights select bottom-up or diagonal zips.
float fastenJacket(inout vec4 point, inout vec3 n, inout mat4 pose, ivec4 bone) {
    float progress = abs(detail.x);
    float top = abs(detail.y) - 1.0;
    float bottom = abs(detail.z);
    float span = top - bottom;
    float neck = mix(0.30, 0.075, smoothstep(0.03, 0.22, span));
    float pull = 0.32 * abs(point.y - top);
    float amount = smoothstep(pull, 1.0, progress);
    if (detail.z < 0.0) {
        float slider = mix(bottom, top + 0.08, progress);
        amount = smoothstep(0.0, 0.16, progress) * (1.0 - smoothstep(slider - 0.08, slider + 0.095, point.y));
    }
    amount *= 1.0 - smoothstep(top, top + neck, point.y);
    if (detail.x < 0.0) {
        float hem = smoothstep(bottom - 0.079, bottom - 0.012, point.y);
        float plain = point.z + 0.080 * vertexColor.r;
        point.z = mix(point.z, plain, hem * smoothstep(0.05, 0.82, amount));
        return 0.0;
    }
    amount *= smoothstep(bottom - 0.119, bottom, point.y);
    vec2 shift = vertexTexCoord * amount;
    if (detail.y < 0.0) {
        float tilt = (point.y - bottom) / span - 0.5;
        shift.x += 0.066 * tilt * amount * smoothstep(0.0, 0.048, abs(vertexTexCoord.x));
    }
    point.xz += shift;
    n.x -= 4.0 * shift.x * n.z;

    // The closed placket bridges both thighs. Balance their weights across the seam.
    if (point.y < 1.13 && abs(point.x) < 0.08 && abs(shift.x) > 0.001) {
        float seam = amount * (1.0 - smoothstep(0.018, 0.08, abs(point.x)));
        vec4 legs = vec4(equal(bone, ivec4(10))) - vec4(equal(bone, ivec4(18)));
        pose += 0.5 * seam * dot(legs, vertexBoneWeights) * (joints[18] - joints[10]);
    }
    // Pin the joined edges to one another. Sleeves, back and tails retain their own motion.
    float placket = (1.0 - smoothstep(0.018, 0.10, abs(point.x))) * smoothstep(0.001, 0.025, abs(shift.x));
    return amount * placket;
}
