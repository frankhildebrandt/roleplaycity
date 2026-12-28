// The same world-space relief cuts across asphalt, its paint and the pavement at the kerb.
// Long waves keep patches of intact road between groups of potholes.
void wear(float dist, float traffic, float edge, inout vec3 color, inout Finish finish) {
    if (dist >= 73.0) return;
    float near = 1.0 - smoothstep(22.0, 73.0, dist);
    vec4 site = noiseOn(level, 0.0061);
    vec4 dirt = noiseOn(level, 0.072);
    float stress = 0.63 * site.r + 0.16 * site.a + 0.21 * dirt.r + 0.045 * traffic + 0.035 * edge;
    float age = smoothstep(0.49, 0.665, stress);
    float amount = age * smoothstep(0.29, 0.58, dirt.r + 0.16 * (dirt.a - 0.5));
    float scale = tilesPerMetre[WEAR];
    vec3 at = vec3(ground(scale), WEAR);
    vec2 dx = stepX.xz * scale, dy = stepY.xz * scale;
    vec3 mask = textureGrad(materialMap, at, dx, dy).rgb;
    vec4 depth = textureGrad(reliefMap, at, dx, dy);
    float exposed = near * amount;
    float hole = exposed * mask.b * (0.50 + 0.45 * traffic);
    vec3 aggregate = mix(vec3(0.18, 0.15, 0.12), vec3(0.58, 0.54, 0.46), depth.z);
    float runoff = smoothstep(0.51, 0.73, dirt.a + 0.22 * (dirt.g - 0.5));
    color = mix(color, aggregate, hole * 0.90);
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

// Keep rain streaks aligned with gravity, including on buildings above sea level.
void runoff(int layer, float dist, inout vec3 color, inout Finish finish) {
    Face face = faceOf(finish.normal, false);
    apply(material(layer, face, vec2(0.0)), face, color, finish);
    float near = 1.0 - smoothstep(13.0, 60.0, dist);
    vec4 stain = noiseOn(face, 0.053);
    color *= 1.0 + 0.24 * (stain.r - 0.5);
    if (near <= 0.0 || face.up.y < 0.94) return;
    Face vertical = Face(face.side, 0.075 * face.up);
    vec4 streak = noiseOn(vertical, 0.23);
    float plinth = layer == CONCRETE ? 1.0 : 0.0;
    float damp = smoothstep(0.49, 0.79, 0.64 * stain.r + 0.36 * streak.r + plinth * 0.06);
    float rust = smoothstep(0.57, 0.73, streak.a) * smoothstep(0.48, 0.65, stain.a);
    color *= 1.0 - near * (damp * vec3(0.19, 0.19, 0.15) + rust * vec3(0.12, 0.19, 0.24));
    color = mix(color, vec3(0.21, 0.26, 0.15), plinth * near * damp * 0.49);
}
