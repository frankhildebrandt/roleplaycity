uniform sampler3D skyVolume;

// Look up the block of air around the player: visible sky and shelter from rain. Outside of it all is open.
vec2 surroundings(vec3 n) {
    if (skylight.w == 0.0) return vec2(1.0, 0.0);
    vec3 cell = (position - skylight.xyz + n * 1.2) / 1.5;
    vec3 q = cell.xzy / vec3(96.0, 96.0, 20.0);
    vec3 border = min(q, 1.0 - q) * vec3(8.0, 8.0, 10.0);
    float inside = clamp(min(min(border.x, border.y), border.z), 0.0, 1.0);
    return mix(vec2(1.0, 0.0), texture(skyVolume, q).rg, inside);
}

// The sky lights a surface from above, sunlit ground from below. Rooms keep about half of the sky.
vec3 ambientLight(vec3 n, float open) {
    vec3 ground = vec3(0.23, 0.20, 0.16) * (domeLight + 0.55 * sunLight * max(sun.y, 0.0));
    vec3 outside = mix(ground, domeLight, 0.5 + 0.5 * n.y);
    vec2 side = normalize(sun.xz + 0.0001);
    outside += (0.06 * sunLight + 0.08 * airLight) * max(dot(n.xz, side), 0.0);
    vec3 indoor = (0.46 * domeLight + 0.095 * sunLight) * (0.86 + 0.14 * n.y);
    return mix(indoor, outside, open);
}
