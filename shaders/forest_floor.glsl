// How much of the ground lies below fallen needles and leaves. Only their paint is both dark and brown, see palette in
// scenery/ground.lua.
float litterOn(vec3 color, float uneven) {
    float dark = 1.0 - smoothstep(0.44, 0.54, dot(color, vec3(0.3, 0.6, 0.1)));
    float brown = smoothstep(0.06, 0.12, color.r - color.b);
    return dark * brown * smoothstep(-0.09, 0.03, color.r - color.g + 0.10 * uneven);
}

// Brown needles with cushions of moss below conifers, a mix of old and fresh leaves below broad crowns.
void forestFloor(float litter, vec4 patches, inout int layer, inout vec3 color) {
    vec4 spots = noiseOn(level, 0.19), fine = noiseOn(level, 0.83);
    bool leafy = color.b / color.g + 0.10 * (spots.a - 0.5) < 0.68;
    vec3 old = mix(vec3(0.80, 0.78, 0.80), vec3(1.16, 1.10, 0.98), smoothstep(0.38, 0.62, fine.r));
    vec3 brown = color * (leafy ? old : mix(vec3(0.84), vec3(1.16, 1.10, 1.02), fine.a));
    float moss = leafy ? 0.0 : smoothstep(0.53, 0.63, 0.6 * patches.g + 0.4 * spots.r);
    color = mix(color, mix(brown, vec3(0.30, 0.40, 0.14) * (0.8 + 0.4 * fine.r), moss), litter);
    layer = moss > 0.5 ? GRASS : leafy && litter > 0.7 ? LEAVES : SOIL;
}
