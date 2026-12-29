// Places in front of the eye, read from the depth of the scene.
uniform sampler2D depthMap;
uniform vec4 lens;          // width and height of the picture one metre away, then the shift of its centre
uniform vec2 depthScale;
uniform float focal;        // rows that one metre covers one metre away

// Return the point behind a place in the picture at this distance.
vec3 pointBehind(vec2 uv, float depth) {
    return vec3((uv * 2.0 - 1.0) * lens.xy + lens.zw, -1.0) * depth;
}

// Return where a point in front of the eye shows in the picture.
vec2 placeOf(vec3 point) {
    return (point.xy / -point.z - lens.zw) / lens.xy * 0.5 + 0.5;
}

// Return the point behind a texel of the full picture, seen from the eye.
vec3 pointAt(ivec2 texel) {
    ivec2 size = textureSize(depthMap, 0);
    texel = clamp(texel, ivec2(0), size - 1);
    float depth = viewDepth(texelFetch(depthMap, texel, 0).r, depthScale.x, depthScale.y);
    return pointBehind(renderUV((vec2(texel) + 0.5) / vec2(size)), depth);
}

// The shorter step stays on the same surface when the other one crosses an edge.
vec3 shorter(vec3 before, vec3 center, vec3 after) {
    vec3 a = center - before, b = after - center;
    return abs(a.z) < abs(b.z) ? a : b;
}

vec3 normalAt(ivec2 texel, vec3 center) {
    vec3 x = shorter(pointAt(texel - ivec2(1, 0)), center, pointAt(texel + ivec2(1, 0)));
    vec3 y = shorter(pointAt(texel - ivec2(0, 1)), center, pointAt(texel + ivec2(0, 1)));
    vec3 n = normalize(cross(x, y));
    return dot(n, center) > 0.0 ? -n : n;
}
