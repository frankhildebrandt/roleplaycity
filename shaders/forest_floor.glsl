// How much of the ground lies below fallen needles and leaves. Only their paint is both dark and brown, see palette in
// scenery/ground.lua.
float litterOn(vec3 color, float uneven) {
    float dark = 1.0 - smoothstep(0.44, 0.54, dot(color, vec3(0.3, 0.6, 0.1)));
    float brown = smoothstep(0.06, 0.12, color.r - color.b);
    return dark * brown * smoothstep(-0.09, 0.03, color.r - color.g + 0.10 * uneven);
}

struct ForestCover {
    float litter, moss, leaves;
};

// Needles and old leaves overlap below neighbouring crowns. Moss grows through the needles.
ForestCover forestFloor(vec3 paint, vec4 patches, inout vec3 color) {
    float litter = litterOn(paint, patches.a - 0.5);
    if (litter <= 0.0) return ForestCover(0.0, 0.0, 0.0);
    vec4 spots = noiseOn(level, 0.19), fine = noiseOn(level, 0.83);
    float leafy = 1.0 - smoothstep(0.65, 0.71, paint.b / max(paint.g, 0.01) + 0.10 * (spots.a - 0.5));
    vec3 old = mix(vec3(0.80, 0.78, 0.80), vec3(1.16, 1.10, 0.98), smoothstep(0.38, 0.62, fine.r));
    vec3 needles = mix(vec3(0.84), vec3(1.16, 1.10, 1.02), fine.a);
    vec3 brown = color * mix(needles, old, leafy);
    float moss = (1.0 - leafy) * smoothstep(0.53, 0.63, 0.6 * patches.g + 0.4 * spots.r);
    color = mix(color, mix(brown, vec3(0.30, 0.40, 0.14) * (0.8 + 0.4 * fine.r), moss), litter);
    return ForestCover(litter, litter * moss, leafy * smoothstep(0.55, 0.85, litter));
}
