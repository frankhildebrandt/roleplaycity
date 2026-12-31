struct RoadEdge {
    float asphalt, gravel, kerb;
};

// Only the outer centimetres of rural asphalt crumble into the shoulder. The same gravel extends
// into the grass in patches and forms the whole bed of an unpaved trail.
RoadEdge roadEdge(float verge, float style, float road, float pixel, float near) {
    if (verge > 2.4) return RoadEdge(0.0, 0.0, 0.0);
    float urban = road * (1.0 - smoothstep(-0.75, -0.25, style));
    if (verge <= -max(0.8, pixel + 0.14)) return RoadEdge(road, 1.0 - urban, urban);
    vec4 spread = vec4(0.0);
    if (urban < 1.0) spread = noiseOn(level, 0.095) - 0.5;
    float worn = (1.0 - urban) * near;
    float rim = verge + worn * (0.12 * spread.a + 0.08 * spread.g);
    float blur = pixel + 0.025 * worn;
    float asphalt = road * (1.0 - smoothstep(-blur, blur, rim));
    float kerb = urban * (1.0 - smoothstep(0.12 - pixel, 0.12 + pixel, verge));
    float scatter = 1.14 * spread.r + near * (0.46 * spread.a + 0.24 * spread.g);
    float reach = mix(0.06, 0.80, road) + mix(0.38, 1.0, road) * scatter;
    float width = mix(0.22, 0.46, road) + min(pixel, 0.18);
    float gravel = (1.0 - urban) * (1.0 - smoothstep(reach - width, reach + width, verge));
    return RoadEdge(asphalt, gravel, kerb);
}

// Separate meshes are fully paved. On terrain, landscape() supplies the visible share of asphalt and slabs.
float pavedShare = 1.0;

// Pavement and wall bases follow the same runoff. Both also need the dirt from this sample.
float pavingRunoff(out vec4 dirt) {
    dirt = noiseOn(level, 0.072);
    return smoothstep(0.51, 0.73, dirt.a + 0.22 * (dirt.g - 0.5));
}

// The same world-space relief cuts across asphalt, its paint and the pavement at the kerb.
// Long waves keep patches of intact road between groups of potholes.
void wear(float dist, float traffic, float edge, bool sealed, inout vec3 color, inout Finish finish) {
    if (dist >= 73.0) return;
    float near = pavedShare * (1.0 - smoothstep(22.0, 73.0, dist));
    vec4 site = noiseOn(level, 0.0061);
    vec4 dirt;
    float runoff = pavingRunoff(dirt);
    float stress = 0.63 * site.r + 0.16 * site.a + 0.21 * dirt.r + 0.045 * traffic + 0.035 * edge;
    float age = smoothstep(0.49, 0.665, stress);
    float amount = age * smoothstep(0.29, 0.58, dirt.r + 0.16 * (dirt.a - 0.5));
    float scale = tilesPerMetre[WEAR];
    vec3 at = vec3(ground(scale), WEAR);
    vec2 dx = stepX.xz * scale, dy = stepY.xz * scale;
    vec3 mask = textureGrad(materialMap, at, dx, dy).rgb;
    vec4 depth = textureGrad(reliefMap, at, dx, dy);
    float exposed = near * amount;
    if (sealed) exposed *= 0.17 + 0.54 * smoothstep(0.39, 0.75, dirt.g);
    float hole = exposed * mask.b * (0.50 + 0.45 * traffic);
    vec3 aggregate = mix(vec3(0.18, 0.15, 0.12), vec3(0.58, 0.54, 0.46), depth.z);
    color = mix(color, aggregate, hole * (sealed ? 0.44 : 0.90));
    color *= 1.0 - exposed * (0.53 * mask.r + 0.23 * mask.g);
    color *= 1.0 - near * (edge * 0.14 + runoff * (0.073 + 0.18 * age)) * vec3(0.84, 0.90, 1.0);
    color = mix(color, vec3(0.27, 0.29, 0.16), near * edge * runoff * (1.0 - traffic) * 0.33);
    finish.normal = tilt(finish.normal, level, (2.0 * depth.xy - 1.004) * exposed);
    finish.open *= mix(1.0, depth.w, exposed);
    finish.gloss = mix(finish.gloss, 0.09, hole);
}

// Squared off road repairs made by a saw cut. Break the seal along the cut with loose stones.
void repair(float near, inout vec3 color) {
    vec2 blocks = position.xz * vec2(0.26, 0.33);
    vec2 key = floor(blocks);
    float choice = grain(key + 451.2);
    vec2 width = vec2(0.085, 0.13) + 0.30 * vec2(grain(key), grain(key + 53.0));
    vec2 edge = abs(fract(blocks) - 0.5) - width;
    float cut = max(edge.x, edge.y) + 0.084 * (noiseOn(level, 0.43).a - 0.5);
    float pixel = 0.005 + 0.23 * (length(stepX.xz) + length(stepY.xz));
    float sealed = 1.0 - smoothstep(-pixel, pixel, cut);
    float seam = 1.0 - smoothstep(0.0, 0.010 + pixel, abs(cut));
    color *= 1.0 - near * step(0.918, choice) * (0.18 * sealed + 0.21 * seam);
}
