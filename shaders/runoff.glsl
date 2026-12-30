// Thin water on the ground: it runs along a gutter to the next drain, or it stays under the edge of a roof while the
// ground around it dries. See Geometry::stream and runoff.vs.

// How far the water reaches into the gutter. The edge wanders with the current.
float gutterDepth(float along) {
    float broad = texture(noiseMap, vec2(0.13 * along, 0.37)).r, fine = texture(noiseMap, vec2(0.9 * along, 0.71)).a;
    return tint.r * pouring() * (0.45 + 0.66 * broad + 0.44 * fine) - uv.y;
}

// The first coordinate counts the metres to the drain, so the ripples and the foam move along with it.
vec3 gutterColor(vec3 v, float dist, float visible, float along, float depth) {
    vec2 broad = texture(noiseMap, vec2(0.31 * along, 0.21 * uv.y)).ra - 0.5;
    vec2 fine = texture(noiseMap, vec2(0.83 * (along + 0.25 * time), 0.45 * uv.y + 0.4)).ar - 0.5;
    vec3 water = waterColor(v, dist, visible, vec3(0.045, 0.050, 0.045), 0.9 * broad + 1.1 * fine);
    float foam = 0.35 * smoothstep(0.62, 0.78, fine.x + 0.5) * smoothstep(0.25, 0.0, depth);
    return mix(water, 0.8 * domeLight + 0.3 * sunLight * visible, foam);
}

// Most of the triangles around it stay empty, so the cover decides before the light.
vec4 runoffColor() {
    bool damp = tint.b > 0.5;
    float dist = length(offset), along = uv.x + 0.6 * time, depth = damp ? 0.0 : gutterDepth(along);
    float rim = length(uv) + 0.5 * (texture(noiseMap, ground(0.9)).a - 0.5);
    float cover = damp ? tint.a * smoothstep(1.0, 0.45, rim)
                        : 0.85 * smoothstep(0.0, 0.12, depth) * smoothstep(0.0, 0.29, uv.x) * smoothstep(55.0, 35.0, dist);
    if (cover < 0.004) discard;
    float visible = sunlight(vec3(0, 1, 0));
    vec3 v = -offset / dist;
    vec3 water = damp ? waterColor(v, dist, visible, vec3(0.02), 0.15 * waves()) : gutterColor(v, dist, visible, along, depth);
    return developed(display(mix(water, airColor(-v), hazeAt(dist))), cover, airLight);
}
