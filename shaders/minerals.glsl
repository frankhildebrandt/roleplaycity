// The same broad patches cross the top and both flanks of a boulder.
const Face outcrop = Face(vec3(1.0, 0.63, 0.0), vec3(0.0, -0.81, 1.0));

bool mineral(int layer) {
    return layer == ROCK || layer == SOIL || layer == GRAVEL;
}

struct TilePair {
    vec2 first, second;
    float blend, detail;
    vec3 mean;
};

vec2 tileShift(float index) {
    return vec2(grain(vec2(index, 17.0)), grain(vec2(index, 53.0)));
}

// Private to this fragment. The first mineral picks the patches for all terrain layers and road gravel.
vec2 firstShift, secondShift;
float tileBlend = -1.0, tileDetail;

// A fixed mip (64 texels across 27 m) keeps the patches anchored as the camera moves.
// Only the translations and weights are shared. Each layer keeps its own offset and colour mean.
TilePair tilesFor(int layer, vec2 shift) {
    if (tileBlend < 0.0) {
        float selector = 10.0 * textureLod(noiseMap, along(outcrop, origin + offset) * 0.037, 3.0).r;
        float first = floor(selector + 0.5), delta = selector - first;
        firstShift = tileShift(first);
        secondShift = tileShift(first + sign(delta));
        tileBlend = smoothstep(0.20, 0.80, abs(delta));
        tileDetail = 1.0 - smoothstep(2.5, 8.0, length(offset));
    }
    return TilePair(shift + firstShift, shift + secondShift, tileBlend, tileDetail, materialMean(layer));
}

// The fivefold scale and rotation use integer entries so that whole tiles dropped by tiled()
// stay invisible. Rotate the slopes back into the original plane.
vec2 fineSlope(int layer, vec2 p, vec2 dx, vec2 dy) {
    const mat2 finer = mat2(4.0, 3.0, -3.0, 4.0);
    vec2 slope = textureGrad(reliefMap, vec3(finer * p, layer), finer * dx, finer * dy).xy * 2.0 - 1.004;
    return (slope * finer) * (0.32 / 5.0);
}

// Only terrain blends several minerals at one pixel. Separate meshes always have the full share.
float mineralShare = 1.0;

// Only one layer and one projection can each exceed half the weight. Fade the ray out before
// the dominant layer, projection or tile changes. Keep gradients independent of these choices.
Grain mineralPlane(int layer, Face face, TilePair tiles, float weight) {
    float scale = tilesPerMetre[layer];
    vec2 p = pattern(face, scale);
    vec2 dx = calm * scale * along(face, stepX), dy = calm * scale * along(face, stepY);
    float depth = smoothstep(0.5, 0.90, min(weight, mineralShare)) * (1.0 - smoothstep(0.15, 0.50, tiles.blend));
    if (depth > 0.0) p += depth * sunk(layer, face, vec3(p + tiles.first, layer), dx, dy);
    vec3 at = vec3(p + tiles.first, layer);
    vec4 texel = textureGrad(materialMap, at, dx, dy), shape = textureGrad(reliefMap, at, dx, dy);
    if (tiles.blend > 0.0) {
        vec3 other = vec3(p + tiles.second, layer);
        texel = mix(texel, textureGrad(materialMap, other, dx, dy), tiles.blend);
        shape = mix(shape, textureGrad(reliefMap, other, dx, dy), tiles.blend);
    }
    Grain g = readGrain(texel, shape, tiles.mean);
    if (tiles.detail > 0.0) g.slope += tiles.detail * fineSlope(layer, p, dx, dy);
    return g;
}

// Accumulate the slopes in world space before projecting onto the actual tangent plane.
void addPlane(int layer, Face face, TilePair tiles, float weight, inout GroundSample sum) {
    if (weight <= 0.0) return;
    Grain g = mineralPlane(layer, face, tiles, weight);
    sum.tone += weight * g.tone;
    sum.height += weight * g.height;
    sum.finish.normal += weight * (face.side * g.slope.x + face.up * g.slope.y);
    sum.finish.gloss += weight * g.gloss;
    sum.finish.open += weight * g.open;
}

// A projection fades to zero as its normal component falls below 0.4. Level ground costs one plane.
GroundSample triplanar(int layer, Face base, vec3 n) {
    const vec3 up = vec3(0.0, 1.0, 0.0);
    vec3 w = max(n * n - 0.16, 0.0);
    w *= w;
    w /= dot(w, vec3(1.0));
    TilePair tiles = tilesFor(layer, vec2(0.0));
    GroundSample sum = GroundSample(vec3(0.0), 0.0, Finish(vec3(0.0), 0.0, 0.0));
    addPlane(layer, Face(base.up, up), tiles, w.x, sum);
    addPlane(layer, base, tiles, w.y, sum);
    addPlane(layer, Face(base.side, up), tiles, w.z, sum);
    vec3 slope = sum.finish.normal;
    sum.finish.normal = normalize(n + slope - n * dot(n, slope));
    return sum;
}
