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

#include "lamp_shadow.glsl"
#include "mover_shadow.glsl"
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

// Share one shadow filter between the two lights. Keep the paired falloff and the order of the colour sums.
// An odd tail reuses a valid lamp with zero energy. People and vehicles cast no shadow on clear glass.
void lampPair(int a, int b, vec3 n, LampView view, out LampRay first, out LampRay second) {
    bool paired = b != 255;
    if (!paired) b = a;
    vec3 u = lamp[a].position - position;
    vec3 w = lamp[b].position - position;
    vec2 d2 = vec2(dot(u, u), dot(w, w));
    vec2 edge = d2 * vec2(lamp[a].edge, lamp[b].edge);
    bvec2 valid = bvec2(edge.x < 1.0, paired && edge.y < 1.0);
    vec2 shade = vec2(lamp[a].shade, lamp[b].shade);
    vec2 falloff = 1.0 - edge * edge;
    vec2 energy = falloff * falloff / (1.0 + d2 * vec2(lamp[a].core, lamp[b].core));
    vec2 open = vec2(1.0);
    for (int j = 0; j < 2; ++j) {
        if (!valid[j]) continue;
        int i = j == 0 ? a : b;
        if (shade[j] > 0.0) open[j] = mix(1.0, lampOpen(i, n, d2[j], view), shade[j]);
#ifndef RPC_PANE
        if (lamp[i].mover >= 0.0 && open[j] > 0.0) open[j] *= moverOpen(i, n, energy[j], view);
#endif
    }
    vec2 inverseLength = inversesqrt(max(d2, vec2(0.0001)));
    u *= inverseLength.x;
    w *= inverseLength.y;
    energy = mix(vec2(0.0), 2.0 * energy * open, valid);
    vec3 p = vec3(0.0), q = vec3(0.0);
    aimed(a, n, energy.x, p);
    aimed(b, n, energy.y, q);
    first = LampRay(u, energy.x * lamp[a].light, p * inverseLength.x);
    second = LampRay(w, energy.y * lamp[b].light, q * inverseLength.y);
}
