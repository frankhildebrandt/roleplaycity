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

#include "spots.glsl"

struct LampRay {
    vec3 direction;
    vec3 energy;
    vec3 twin;      // turns the direction from the middle of two headlights to one of them
};

// Shape the light of a cone.
void aimed(int i, vec3 n, inout float energy, inout vec3 twin) {
    if (energy <= 0.0 || lamp[i].place > -1.5) return;
    int spot = int(-1.5 - lamp[i].place);
    energy *= spotShare(spot, lamp[i].position - position, n);
    twin = spotTwin(spot);
}

// Fetch two independent shadows in parallel. An odd tail reuses a valid lamp with zero energy.
void lampPair(int a, int b, vec3 n, out LampRay first, out LampRay second) {
    bool paired = b != 255;
    if (!paired) b = a;
    vec3 u = lamp[a].position - position;
    vec3 w = lamp[b].position - position;
    vec2 d2 = vec2(dot(u, u), dot(w, w));
    vec2 edge = d2 * vec2(lamp[a].edge, lamp[b].edge);
    bvec2 valid = bvec2(edge.x < 1.0, paired && edge.y < 1.0);
    vec2 shade = vec2(lamp[a].shade, lamp[b].shade);
    float left = valid.x && shade.x > 0.0 ? lampOpen(a, n) : 1.0;
    float right = valid.y && shade.y > 0.0 ? lampOpen(b, n) : 1.0;
    vec2 inverseLength = inversesqrt(max(d2, vec2(0.0001)));
    u *= inverseLength.x;
    w *= inverseLength.y;
    vec2 falloff = 1.0 - edge * edge;
    vec2 energy = falloff * falloff / (1.0 + d2 * vec2(lamp[a].core, lamp[b].core));
    energy *= mix(vec2(1.0), vec2(left, right), shade);
    energy = mix(vec2(0.0), 2.0 * energy, valid);
    vec3 p = vec3(0.0), q = vec3(0.0);
    aimed(a, n, energy.x, p);
    aimed(b, n, energy.y, q);
    first = LampRay(u, energy.x * lamp[a].light, p * inverseLength.x);
    second = LampRay(w, energy.y * lamp[b].light, q * inverseLength.y);
}
