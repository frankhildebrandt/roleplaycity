// Enlarge a smaller picture that keeps its depth in one channel. Neighbours at another depth belong
// to another surface.
vec4 enlarged(sampler2D map, int channel, float depth, vec2 uv) {
    ivec2 size = textureSize(map, 0);
    vec2 place = renderUV(uv) * vec2(size) - 0.5;
    ivec2 base = ivec2(floor(place));
    vec2 part = place - vec2(base);
    vec4 sum = vec4(0.0);
    float weights = 0.0;
    for (int i = 0; i < 4; ++i) {
        ivec2 corner = ivec2(i & 1, i >> 1);
        vec4 texel = texelFetch(map, clamp(base + corner, ivec2(0), size - 1), 0);
        vec2 share = mix(1.0 - part, part, vec2(corner));
        float weight = (share.x * share.y + 0.001) / (0.02 + abs(texel[channel] - depth) / depth);
        sum += texel * weight;
        weights += weight;
    }
    return sum / weights;
}
