#ifdef RPC_PICTURES
uniform sampler2DArray portraits;    // square root of the reflected share, multiplied by the cover

vec4 portraitAt(vec2 cell, vec2 at, float layer, float lod) {
    cell.x = mod(cell.x, cardViews.x);
    return textureLod(portraits, vec3((cell + at) / cardViews, layer), lod);
}

// Closer than the picture was taken its texels would show. The leaves of the near trees fray its edge and its surface.
Grain foliage(int layer, vec2 metres) {
    vec3 at = vec3(metres * tilesPerMetre[layer], layer);
    vec2 dx = calm * dFdx(at.xy), dy = calm * dFdy(at.xy);
    vec4 texel = textureGrad(materialMap, at, dx, dy);
    vec4 mean = textureLod(materialMap, vec3(0.5, 0.5, layer), 16.0);
    return Grain(sqrt(texel.rgb / max(mean.rgb, 0.01)), vec2(0.0), texel.a - mean.a, 0.0, 1.0);
}

// The same uneven gaps as in the crown of a near tree, which are smaller than the texels of its picture.
vec2 clumpsAt(vec2 at) {
    return textureGrad(noiseMap, at, dFdx(at), dFdy(at)).ra - 0.5;
}

// Blend the pictures from the nearest directions. The crown is round, so its light needs no picture of its own.
// Return how thick the crown is here, from zero at its edge to one, or below zero for wood.
float portrait(vec3 view, vec2 corner, float height, vec3 v, inout vec3 color, inout Finish finish) {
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
    if (low.a < 0.02) discard;
    vec3 root = low.rgb / low.a;
    color = pow(root * root, vec3(1.0 / 2.2));
    float wood = smoothstep(-0.03, 0.03, color.r - color.g);
    vec2 p = (corner - 0.5) * cardSize;
    bool broad = view.z < firstFir;
    Grain leaves = foliage(broad ? LEAVES : NEEDLES, p * height);
    vec2 clumps = clumpsAt((broad ? 0.34 : 0.62) * height * p);
    // Smaller pictures average thin branches away. Raise their cover again.
    if (low.a * (1.0 + 0.25 * lod) + (1.0 - wood) * (0.9 * leaves.height + (broad ? 1.6 : 1.9) * (clumps.x + clumps.y)) < 0.5) discard;
    color *= mix((broad ? 1.07 : 1.09) * leaves.tone * tint.rgb, vec3(1.0), wood);
    vec3 side = normalize(vec3(v.z, 0.0, -v.x)), up = cross(v, side);
    p = (p - vec2(0.0, 0.114)) * vec2(1.0, 0.62);
    float deep = sqrt(max(0.05 - dot(p, p), 0.004));
    finish.normal = normalize(mix(side * p.x + up * p.y + v * deep, vec3(v.x, 0.0, v.z), step(0.5, wood)));
    return wood > 0.5 ? -1.0 : (deep - 0.063) / 0.161;
}
#else
// The OpenGL reference has no pictures and shows a plain crown with a stem instead.
float portrait(vec3 view, vec2 corner, float height, vec3 v, inout vec3 color, inout Finish finish) {
    vec2 p = (corner - 0.5) * cardSize + vec2(0.0, 0.49);
    float t = (p.y - tint.g) / (1.0 - tint.g);
    float reach = tint.g < 0.4 ? (1.0 - t) * step(-0.05, t) : sqrt(max(1.0 - t * t, 0.0));
    bool crown = abs(p.x) < tint.r * reach;
    if (!crown && (abs(p.x) > 0.018 || p.y > tint.g)) discard;
    color = crown ? view.z < firstFir ? vec3(0.44, 0.60, 0.29) : vec3(0.24, 0.42, 0.33) : vec3(0.36, 0.29, 0.22);
    finish.normal = normalize(vec3(v.x, crown ? 0.6 : 0.0, v.z));
    return crown ? 1.0 : -1.0;
}
#endif

// The leaves of a broad crown shade each other as far as shadows reach. A picture is flat and has to be told.
float ownShade(float layer) {
    if (layer >= firstFir) return 1.0;
    return 1.0 - 0.42 * max(inLayer(0, vec3(0.0)).w, max(inLayer(1, vec3(0.0)).w, inLayer(2, vec3(0.0)).w));
}
