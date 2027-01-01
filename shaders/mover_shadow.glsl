// People and vehicles have cubes of their own in the last layer of the atlas: a row per lamp, a column per face. They
// are drawn anew in every frame, so their shadows follow every step.
const float moverTiles = 6.0;

// Place on a face, number of the face and distance along its axis.
vec4 moverPlace(vec3 ray) {
    vec3 size = abs(ray);
    float face = 4.0;
    if (size.x > size.y && size.x > size.z) { ray = ray.yzx; face = 0.0; }
    else if (size.y > size.z) { ray = ray.zxy; face = 2.0; }
    return vec4(lampFace(ray, face, true).xyz, abs(ray.z));
}

// Most places see nobody before the lamp. Keep the order of the bits in step with MoverLamps::mark.
bool moverBefore(vec3 ray, int row) {
    vec4 p = moverPlace(ray);
    ivec2 cell = min(ivec2(p.xy * 16.0), ivec2(15));
    int bit = (row * 6 + int(p.z)) * 256 + cell.y * 16 + cell.x;
    return (moverCells[bit >> 7][(bit >> 5) & 3] & (1u << uint(bit & 31))) != 0u;
}

// Compare a point around the lamp with its cube, moved toward the lamp by some metres.
float moverTap(vec3 ray, float row, float texel, float lift) {
    vec4 p = moverPlace(ray);
    vec2 uv = clamp(p.xy, 0.501 * texel, 1.0 - 0.501 * texel);
    return texture(lampShadow, vec4((vec2(p.z, row) + renderUV(uv)) / moverTiles, 7.0, lampDepth(p.w - lift)));
}

// Average a ring of points on the lit surface itself, which cannot shade its own slope.
float moverRing(vec3 ray, vec3 a, vec3 b, float row, float texel, float lift) {
    return 0.25 * (moverTap(ray + a, row, texel, lift) + moverTap(ray - a, row, texel, lift)
                 + moverTap(ray + b, row, texel, lift) + moverTap(ray - b, row, texel, lift));
}

// A lamp is no point. Whatever stands close to the ground keeps a crisp outline, the shadow of a head far above it is
// soft. Of several lamps the weak ones only blur the shadows of the others.
float moverOpen(int i, vec3 n, float light, LampView view) {
    float strength = fract(lamp[i].mover) * smoothstep(0.05, 0.10, light);
    if (strength == 0.0) return 1.0;
    vec3 ray = (origin - lamp[i].position) + offset;
    float dist = length(ray);
    if (dist < 0.5) return 1.0;
    float row = floor(lamp[i].mover);
    if (!moverBefore(ray, int(row))) return 1.0;
    float texel = 0.5 * view.texel;
    float span = 2.0 * dist * texel;
    float slant = 1.0 - clamp(-dot(n, ray) / dist, 0.0, 1.0);
    ray += n * (0.006 + span * (0.4 + 1.2 * slant));
    vec3 a = normalize(abs(n.y) > 0.7 ? vec3(0.0, n.z, -n.y) : vec3(n.z, 0.0, -n.x)), b = cross(n, a);
    const float low = 0.45;
#ifdef RPC_FIGURE
    // Folds and curves hide the edge of a shadow, so a single ring will do.
    float nearby = max(0.03, span);
    return mix(1.0, moverRing(ray, nearby * a, nearby * b, row, texel, 0.01), strength);
#else
    float crisp = 0.75 * span, soft = max(0.07, 1.5 * span);
    float wide = moverRing(ray, soft * a, soft * b, row, texel, low);
    if (wide == 0.0) return 1.0 - strength;
    float all = moverRing(ray, crisp * a, crisp * b, row, texel, 0.004);
    if (wide < 1.0) wide = 0.5 * (wide + moverRing(ray, 0.5 * soft * (a + b), 0.5 * soft * (a - b), row, texel, low));
    float shade = 1.0 - wide;
    if (all < 1.0) shade += moverRing(ray, crisp * a, crisp * b, row, texel, low) - all;
    return 1.0 - clamp(shade, 0.0, 1.0) * strength;
#endif
}
