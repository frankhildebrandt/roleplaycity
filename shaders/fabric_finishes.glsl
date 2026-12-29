// The grain follows the cut in UV metres, even when the joints bend and turn.
vec3 satinFinish(vec3 cloth, vec3 n, vec3 v) {
    vec3 weft = dFdy(offset) * dFdx(uv.y) - dFdx(offset) * dFdy(uv.y);
    vec3 across = weft - n * dot(n, weft);
    vec3 key = pass >= 2 ? normalize(vec3(0.65, 0.78, -0.75)) : sun;
    vec3 h = normalize(key + v);
    float slope = dot(h, across);
    float band = exp(-34.0 * slope * slope / max(dot(across, across), 1e-18));
    float specular = max(dot(n, h), 0.0);
    float reflection = 0.24 * pow(specular, 19.0) + 0.27 * pow(specular, 6.0) * band;
    float edge = 1.0 - clamp(dot(n, v), 0.0, 1.0);
    return mix(0.87 * cloth, vec3(1.0, 0.98, 0.95), reflection + 0.21 * edge * edge);
}

// Use the rose embroidery from the fabric atlas over an open diamond ground.
// Close the tiny holes before they get smaller than a pixel.
vec3 floralLace(vec3 cloth) {
    vec2 p = mat2(0.91, 0.415, -0.415, 0.91) * uv * 12.2 + vec2(0.25, 0.25);
    p += 0.075 * sin(p.yx * 3.14);
    vec3 rose = fabricMask(texture0, fabricTiles[16], p, dFdx(p), dFdy(p));
    vec2 vine = uv * vec2(-8.0, 7.5);
    vec3 leaf = fabricMask(texture0, fabricTiles[20], vine, dFdx(vine), dFdy(vine));
    vec2 mesh = vec2(uv.x + uv.y, uv.x - uv.y) * 249.0;
    vec2 thread = abs(fract(mesh) - 0.5);
    vec2 pixel = fwidth(mesh);
    float threshold = 0.155 + 0.355 * smoothstep(0.32, 0.90, max(pixel.x, pixel.y));
    float stitch = max(rose.r + rose.g, 0.46 * (leaf.r + leaf.g));
    if (stitch < 0.14 && min(thread.x, thread.y) > threshold) discard;
    vec3 yarn = mix(cloth, vec3(1.0, 0.97, 0.91), 0.12);
    float relief = 0.80 + 0.26 * smoothstep(0.04, 0.46, stitch) + 0.22 * (rose.b - 0.5);
    return mix(cloth * 0.73, yarn * relief, smoothstep(0.015, 0.22, stitch));
}

// Short pile absorbs the front light and lifts the colour at grazing angles.
vec3 velvetFinish(vec3 cloth, float facing) {
    float edge = 1.0 - facing;
    vec3 nap = 0.46 * cloth + vec3(0.14, 0.12, 0.14);
    return cloth * (0.65 + 0.09 * edge) + nap * edge * edge;
}

vec3 fabricFinish(int finish, int role, int id, vec3 cloth) {
    vec3 n = normalize(normal), v = -normalize(offset);
    if (!gl_FrontFacing) n = -n;
    float facing = clamp(dot(n, v), 0.0, 1.0);
    if (role == 4) return mix(vec3(0.62, 0.51, 0.39), vec3(1.0, 0.97, 0.87), facing);
    if (role != 0) return mix(colDiffuse.rgb * 0.82, cloth, 0.22);
    if (id == 1) cloth = mix(colDiffuse.rgb, cloth, 0.36);
    if (finish == 1) return satinFinish(cloth, n, v);
    if (finish == 2) return floralLace(cloth);
    return velvetFinish(cloth, facing);
}
