#ifdef RPC_GPU
layout(std140) readonly buffer Cells {
    uvec4 lampCells[];
};
#else
uniform usampler3D lampCells;
#endif
uniform sampler2DArrayShadow lampShadow;

// Both backends use the x, z, y, level order of LampGrid::insert.
uvec4 lampCell(ivec3 cell, int level) {
#ifdef RPC_GPU
    return lampCells[cell.x + 64 * (cell.z + 64 * (cell.y + 16 * level))];
#else
    return texelFetch(lampCells, ivec3(cell.xz, cell.y + 16 * level), 0);
#endif
}

// Up to sixteen lamps reach a cell, packed as bytes. The coarse grid continues where the fine one ends.
uvec4 lampsNearby() {
    if (lampGrid[0].w == 0.0) return uvec4(0xffffffffu);
    for (int i = 0; i < 2; ++i) {
        ivec3 cell = ivec3(floor((position - lampGrid[i].xyz) / lampGrid[i].w));
        if (all(greaterThanEqual(cell, ivec3(0))) && all(lessThan(cell, ivec3(64, 16, 64))))
            return lampCell(cell, i);
    }
    return uvec4(0xffffffffu);
}

// The value 255 ends a list.
int lampAt(uvec4 list, int i) {
    return int((list[i >> 2] >> uint(8 * (i & 3))) & 255u);
}

// Compare with the depth cube of a lamp. A step along the normal keeps lit walls free of their own shadow.
float lampOpen(int i, vec3 n) {
    vec3 ray = position - lamp[i].position;
    vec3 size = abs(ray);
    ray += n * (0.03 + 0.02 * max(size.x, max(size.y, size.z)));
    size = abs(ray);
    vec3 q = vec3(ray.xy, ray.z);
    float face = 4.0;
    if (size.x > size.y && size.x > size.z) { q = vec3(ray.yz, ray.x); face = 0.0; }
    else if (size.y > size.z) { q = vec3(ray.zx, ray.y); face = 2.0; }
    if (q.z < 0.0) face += 1.0;
    else q.x = -q.x;
    float depth = abs(q.z);
    vec2 uv = clamp(q.xy / depth * 0.5 + 0.5, 0.5 / 128.0, 1.0 - 0.5 / 128.0);
    vec2 place = vec2(mod(lamp[i].place, 12.0), floor(lamp[i].place / 12.0));
    float compare = 0.5 + 0.5 * (32.5 - 32.0 / (depth * 0.99 - 0.02)) / 31.5;
    return texture(lampShadow, vec4((place + renderUV(uv)) / 12.0, face, compare));
}

// Light that arrives from a lamp and its direction, before the angle of the surface counts.
vec3 lampEnergy(int i, vec3 n, out vec3 l) {
    vec3 delta = lamp[i].position - position;
    float d2 = dot(delta, delta);
    float edge = d2 * lamp[i].edge;
    l = delta * inversesqrt(max(d2, 0.0001));
    if (edge >= 1.0) return vec3(0.0);
    float share = (1.0 - edge * edge) * (1.0 - edge * edge) / (1.0 + d2 * lamp[i].core);
    if (lamp[i].shade > 0.0) share *= mix(1.0, lampOpen(i, n), lamp[i].shade);
    return 2.0 * share * lamp[i].light;
}
