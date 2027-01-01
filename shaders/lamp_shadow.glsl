// Each cube layer holds twelve rows and columns. Spots use a separate layer.
const float lampTiles = 12.0;
const float lampFaceSize = 128.0;

// All lights reaching a fragment share the camera distance and the size of one cube face.
struct LampView {
    float texel, eye2;
    bool reduced;
};

LampView lampView() {
    float extent = max(float(textureSize(lampShadow, 0).x), 1.0);
    return LampView(lampTiles / extent, dot(offset, offset), extent < lampTiles * lampFaceSize);
}

// LampShadows::clip maps 0.5 to 32 metres on each axis to the D16 depth range.
float lampDepth(float depth) {
    return clamp(0.5 + 0.5 * (32.5 - 32.0 / max(depth, 0.5)) / 31.5, 0.0, 1.0);
}

// A cyclic permutation puts the face axis last. Only positive faces reverse the horizontal axis.
vec4 lampFace(vec3 q, float face, bool fine) {
    if (q.z < 0.0) face += 1.0;
    else q.x = -q.x;
    float depth = abs(q.z);
    float compare = lampDepth(fine ? depth - 0.003 : depth * 0.99 - 0.02);
    return vec4(q.xy * (0.5 / depth) + 0.5, face, compare);
}

// Leave half a texel plus rounding room for the hardware's four comparisons, even on the last tile.
float lampTap(vec2 tile, float texel, vec4 p, vec2 delta) {
    vec2 uv = clamp(p.xy + delta, 0.501 * texel, 1.0 - 0.501 * texel);
    p.xy = (tile + renderUV(uv)) / lampTiles;
    return texture(lampShadow, p);
}

// The second comparison lies between the first and its bound. At the centre, the contact
// comparison gives a tighter lower bound than zero because it uses the same four texels.
vec2 lampBand(vec2 tile, float texel, vec4 p, vec2 delta, float other, float bound) {
    float first = lampTap(tile, texel, p, delta);
    if (first == bound) return vec2(first);
    p.w = other;
    return vec2(first, lampTap(tile, texel, p, delta));
}

// Blend fixed light-space depths 25 mm apart to avoid a jump when a receiver moves.
// The centre's loss of shadow isolates low casters. Use half a texel at an edge, capped for smaller
// cubes. Pull the taps in on both sides of the edge to preserve narrow shadows and gaps.
float lampFilter(vec2 tile, float texel, vec4 p, float depth, float open) {
    const float slices = 40.0;
    float z = depth * (0.965 * slices);
    float base = floor(z);
    float certain = open > 0.5 ? 1.0 : 0.0;
    p.w = lampDepth((base - 1.0 + certain) / slices);
    float other = lampDepth((base - certain) / slices);
    vec2 centre = open < 1.0 ? lampBand(tile, texel, p, vec2(0.0), other, max(open, certain)) : vec2(1.0);
    if (open == 0.0 && centre.y == 1.0) return 0.0;
    float solid = smoothstep(0.0, 0.5, abs(open - 0.5));
    float radius = min(0.5 * texel, 0.75 / lampFaceSize) * (1.0 - 0.15 * solid);
    vec2 a = vec2(radius), b = vec2(-radius, radius);
    vec2 sum = lampBand(tile, texel, p, a, other, certain) + lampBand(tile, texel, p, -a, other, certain)
             + lampBand(tile, texel, p, b, other, certain) + lampBand(tile, texel, p, -b, other, certain);
    vec2 result = 0.2 * (sum + centre) - smoothstep(0.0, 1.0, centre - open);
    float t = smoothstep(base, base + 1.0, z);
    return mix(max(0.0, result.x), max(0.0, result.y), certain > 0.0 ? 1.0 - t : t);
}

// Four bilinear taps cover a tent of three texels and round off the steps of an oblique edge. Only the texels on an edge
// need them, towards full light and full shadow the plain tap takes over without a seam. The share scales the effect.
float lampTent(vec2 tile, float texel, vec4 p, float open, float share) {
    float edge = share * smoothstep(0.0, 0.35, min(open, 1.0 - open));
    if (edge == 0.0) return open;
    vec2 a = vec2(0.75, 0.25) * texel, b = vec2(-0.25, 0.75) * texel;
    float sum = lampTap(tile, texel, p, a) + lampTap(tile, texel, p, -a) + lampTap(tile, texel, p, b)
              + lampTap(tile, texel, p, -b);
    return mix(open, 0.25 * sum, edge);
}

// Fade the wide filter into a shared edge. At most three centre taps meet at a cube corner,
// each with its own face orientation and depth. No filter tap ever crosses an atlas tile.
// The tent only rounds off the coarse comparison.
float lampCube(vec3 ray, vec2 tile, float texel, bool fine, float tent) {
    vec3 size = abs(ray);
    vec3 q = ray;
    float face = 4.0;
    if (size.x > size.y && size.x > size.z) { q = ray.yzx; face = 0.0; }
    else if (size.y > size.z) { q = ray.zxy; face = 2.0; }
    float depth = abs(q.z);
    if (depth <= 0.5) return 1.0;
    vec4 p = lampFace(q, face, fine);
    float open = lampTap(tile, texel, p, vec2(0.0));
    vec2 border = depth - abs(q.xy);
    float rim = min(border.x, border.y);
    if (rim < depth * texel) {
        vec2 w = 1.0 - smoothstep(0.0, depth * texel, border);
        if (w.x > 0.0) open += w.x * lampTap(tile, texel, lampFace(q.yzx, mod(face + 2.0, 6.0), fine), vec2(0.0));
        if (w.y > 0.0) open += w.y * lampTap(tile, texel, lampFace(q.zxy, mod(face + 4.0, 6.0), fine), vec2(0.0));
        return clamp(open / (1.0 + w.x + w.y), 0.0, 1.0);
    }
    float interior = smoothstep(depth * texel, 3.0 * depth * texel, rim);
    return mix(open, fine ? lampFilter(tile, texel, p, depth, open) : lampTent(tile, texel, p, open, tent), interior);
}

// Keep the ray camera-relative in large towns. Fade results, never comparison depths, as the eye moves.
// A tilted receiver needs the span of a texel along both transverse axes, including both faces at a seam.
// Clear glass returns only a few per cent of a lamp, so a pane makes do with the plain comparison.
float lampOpen(int i, vec3 n, float d2, LampView view) {
    vec3 ray = (origin - lamp[i].position) + offset;
    vec3 size = abs(ray);
    float depth = max(size.x, max(size.y, size.z));
    if (depth <= 0.5 || lamp[i].place < 0.0) return 1.0;
    vec2 tile = vec2(mod(lamp[i].place, lampTiles), floor(lamp[i].place / lampTiles));
    float span = 2.0 * depth * view.texel;
#ifdef RPC_PANE
    float lift = max(0.03 + 0.02 * depth, view.reduced ? 1.55 * span : 0.0);
    return lampCube(ray + n * lift, tile, view.texel, false, 0.0);
#else
    float range2 = max(view.eye2, d2);
    float fine = 0.0;
    const float limit = 3.5 * 3.5;
    if (range2 < limit)
        fine = (1.0 - smoothstep(4.0, limit, range2)) * smoothstep(0.45, 0.85, -dot(n, ray) / depth);
    float open = 1.0;
    if (fine < 1.0) {
        float coarse = 0.03 + 0.02 * depth;
        if (view.reduced) coarse = max(coarse, 1.55 * span);
        float tent = view.reduced ? 0.0 : 1.0 - smoothstep(0.0, 0.3, fine);
        open = lampCube(ray + n * coarse, tile, view.texel, false, tent);
    }
    if (fine == 0.0) return open;

    vec3 across = 1.0 - smoothstep(0.0, 4.0 * span, size - max(size.yzx, size.zxy));
    float bias = 0.001 + span * (0.3 + dot(across, abs(n)));
    return mix(open, lampCube(ray + n * bias, tile, view.texel, true, 0.0), fine);
#endif
}
