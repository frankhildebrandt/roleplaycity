#ifdef RPC_CARD
uniform sampler2DArray portraits;    // square root of the reflected share, multiplied by the cover

vec4 portraitAt(vec2 cell, vec2 at, float layer, float lod) {
    cell.x = mod(cell.x, cardViews.x);
    return textureLod(portraits, vec3((cell + at) / cardViews, layer), lod);
}

// Blend the pictures from the nearest directions. The crown is round, so its light needs no picture of its own.
void portrait(vec3 view, vec2 corner, vec3 v, inout vec3 color, inout Finish finish) {
    vec2 at = vec2(corner.x, 1.0 - corner.y);
    vec2 texels = at * vec2(textureSize(portraits, 0).xy) / cardViews;
    float lod = max(0.0, 0.5 * log2(max(dot(dFdx(texels), dFdx(texels)), dot(dFdy(texels), dFdy(texels)))));
    vec2 cell = min(floor(view.xy), vec2(cardViews.x, cardViews.y - 2.0));
    vec2 share = view.xy - cell;
    share.x = smoothstep(0.2, 0.8, share.x);
    vec4 low = mix(portraitAt(cell, at, view.z, lod), portraitAt(cell + vec2(1.0, 0.0), at, view.z, lod), share.x);
    if (share.y > 0.01) {
        vec4 high = mix(portraitAt(cell + vec2(0.0, 1.0), at, view.z, lod),
                        portraitAt(cell + vec2(1.0, 1.0), at, view.z, lod), share.x);
        low = mix(low, high, share.y);
    }
    // Smaller pictures average thin branches away. Raise their cover again.
    if (low.a * (1.0 + 0.25 * lod) < 0.5) discard;
    vec3 root = low.rgb / low.a;
    color = pow(root * root, vec3(1.0 / 2.2));
    vec3 side = normalize(vec3(v.z, 0.0, -v.x)), up = cross(v, side);
    vec2 p = (corner - vec2(0.5, 0.6)) * cardSize * vec2(1.0, 0.62);
    finish.normal = normalize(side * p.x + up * p.y + v * sqrt(max(0.05 - dot(p, p), 0.004)));
}
#else
// The OpenGL reference has no pictures and shows a plain crown instead.
void portrait(vec3 view, vec2 corner, vec3 v, inout vec3 color, inout Finish finish) {
    if (abs(corner.x - 0.5) > 0.3 * (1.1 - corner.y) * step(0.3, corner.y) + 0.02) discard;
    color = vec3(0.28, 0.40, 0.25);
    finish.normal = normalize(vec3(v.x, 0.6, v.z));
}
#endif
