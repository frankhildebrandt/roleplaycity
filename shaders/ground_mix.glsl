// Fallen leaves occupy one extra slot after the contiguous ground materials.
const int LEAF_SLOT = ROCK + 1;
const int GROUND_COUNT = LEAF_SLOT + 1;
const float minCover = 0.04;

// The colours in scenery/ground.lua interpolate across the grid. Damp hollows show earth through the turf,
// pale beaches collect sand and exposed slopes shed their loose stones.
void groundLayers(vec3 paint, float up, float uneven, float wet, ForestCover forest, out float share[GROUND_COUNT]) {
    float green = paint.g - max(paint.r, paint.b);
    float light = dot(paint, vec3(0.3, 0.6, 0.1));
    float turf = smoothstep(0.022, 0.060, green + 0.05 * uneven) *
                 smoothstep(0.38, 0.43, min(light, 0.51) + 0.28 * uneven - 0.035 * wet);
    float beach = smoothstep(0.43, 0.54, min(paint.b, paint.r - 0.16) + 0.08 * uneven) *
                  smoothstep(0.13, 0.19, paint.r - paint.b);
    float grey = max(paint.r, paint.g) - paint.b;
    float stone = smoothstep(0.36, 0.40, light) * (1.0 - smoothstep(0.54, 0.58, light));
    float scree = stone * (1.0 - smoothstep(0.08, 0.13, grey + 0.06 * uneven));
    float steep = 1.0 - smoothstep(0.73, 0.79, up + clamp(0.65 * uneven, -0.10, 0.10));
    float high = smoothstep(155.0, 285.0, position.y);
    float rock = smoothstep(0.0, 0.09, 0.13 * high + 0.7 * (1.0 - up) - uneven);
    float stones = (1.0 - steep) * (1.0 - forest.litter) * scree;
    float sand = (1.0 - steep - stones) * beach;
    float earth = 1.0 - steep - stones - sand;
    float soil = earth * (1.0 - turf);
    share[GRASS] = earth * turf + soil * forest.moss;
    share[SOIL] = soil * (1.0 - forest.moss - forest.leaves);
    share[LEAF_SLOT] = soil * forest.leaves;
    share[GRAVEL] = stones * (1.0 - rock);
    share[SAND] = sand;
    share[ROCK] = steep + stones * rock;
}

// A complete cover already has its final normal, including any tilt of the paving slab.
void mixGround(vec3 top, Finish surface, float share, inout vec3 color, inout Finish finish) {
    if (share >= 1.0) {
        color = top;
        finish = surface;
        return;
    }
    color = mix(color, top, share);
    finish = Finish(normalize(mix(finish.normal, surface.normal, share)), mix(finish.gloss, surface.gloss, share),
                    mix(finish.open, surface.open, share));
}

// Each layer starts on the same unperturbed surface.
float groundSample(int layer, float green, inout vec3 color, inout Finish finish) {
    GroundSample surface = groundMaterial(layer, level, finish.normal);
    if (layer == SOIL) color *= mix(vec3(1.0), vec3(1.06, 0.91, 0.85), green);
    if (layer == ROCK) color = mix(color, vec3(dot(color, vec3(0.3, 0.6, 0.1))), 0.65 * green);
    color *= surface.tone;
    finish = surface.finish;
    if (layer == GRASS) finish.gloss = 0.0;
    return surface.height;
}

// Only visible minerals compete for the parallax ray. Grass, leaves and sand cost no ray.
// Scale the natural layers and the road gravel together before looking up their heights.
vec2 reliefWeights(float share[GROUND_COUNT], vec2 cover) {
    vec3 loose = max(vec3(share[SOIL], share[GRAVEL], share[ROCK]) - minCover, 0.0);
    float total = cover.x * dot(loose, vec3(1.0)) + cover.y;
    return cover / max(total, 0.000001);
}

// A single sample suffices away from a border. At a junction even a third material can taper off smoothly.
// Raised grains catch more light and stand out above their neighbours.
void groundCover(float share[GROUND_COUNT], float green, float scale, inout vec3 color, inout Finish finish) {
    vec3 tone = vec3(0.0), normal = vec3(0.0);
    float total = 0.0, gloss = 0.0, open = 0.0;
    for (int i = GRASS; i < GROUND_COUNT; ++i) {
        float weight = share[i];
        if (weight <= minCover) continue;
        vec3 base = color;
        Finish surface = finish;
        int layer = i == LEAF_SLOT ? LEAVES : i;
        mineralShare = (weight - minCover) * scale;
        float height = groundSample(layer, green, base, surface);
        if (weight >= 1.0 - minCover) {
            color = base;
            finish = surface;
            return;
        }
        weight = smoothstep(minCover, 1.0 - minCover, weight) * (0.35 + 1.5 * height);
        total += weight;
        tone += weight * base;
        normal += weight * surface.normal;
        gloss += weight * surface.gloss;
        open += weight * surface.open;
    }
    color = tone / total;
    finish = Finish(normalize(normal), gloss / total, open / total);
}
