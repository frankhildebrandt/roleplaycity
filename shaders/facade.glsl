// Geometry::wallUV stores half the building span here. Loose hardware and garden walls have none.
bool hasWallUV() {
    return secondary.x >= 0.01;
}

// Salt collects in mortar and on rough edges left by receding water.
void masonry(bool salt, float joint, vec4 fleck, float exposure, float near, inout vec3 color, inout Finish finish) {
    float rough = 0.39 * fleck.a + 0.27 * fleck.g + 0.34 * fleck.r;
    float chalk = smoothstep(0.50, 0.77, rough + 0.19 * joint);
    float deposit = near * exposure * chalk;
    vec3 lime = salt ? vec3(0.89, 0.85, 0.76) : vec3(0.73, 0.67, 0.57);
    color = mix(color, lime, deposit * (salt ? 0.63 : 0.26));
    finish.gloss *= 1.0 - deposit;
}

const float splashHeight = 0.33;

// The first value feeds porous walls, the second is dirt splashed onto any surface, including steel.
vec2 pavingWater(float stain, float grit) {
    vec4 dirt;
    float runoff = pavingRunoff(dirt);
    float pool = smoothstep(0.36, 0.67, 0.56 * dirt.r + 0.44 * stain);
    float reach = 1.0 - smoothstep(0.0, mix(0.12, splashHeight, runoff), uv.y);
    return vec2(0.09 + 0.43 * pool + 0.15 * runoff, reach * (0.21 + 0.52 * runoff + 0.27 * grit));
}

struct Damp {
    float base, rim, splash, leak;
};

// The corner pipes stand 54 cm in from a terrace's party line. Sheltered pores
// wick water higher up the wall and leave a broken tide mark as they dry.
Damp wetWall(vec4 stain, vec4 fleck, float flow, float wick) {
    if (!hasWallUV()) return Damp(0.0, 0.0, 0.0, 0.0);
    float edge = secondary.x - abs(uv.x);
    float pipe = 1.0 - smoothstep(0.06, 0.21 + 0.23 * stain.g, abs(edge - 0.54));
    float leak = pipe * smoothstep(0.29, 0.62, flow) * (0.25 + 0.75 * stain.a);
    if (uv.y > 1.30) return Damp(0.0, 0.0, 0.0, leak);
    vec2 paving = pavingWater(stain.a, fleck.g);
    float rise = paving.x + 0.16 * leak + wick;
    float line = uv.y - rise - 0.20 * (fleck.r - 0.5) - 0.08 * (fleck.a - 0.5);
    float base = 1.0 - smoothstep(-0.19, 0.06, line);
    float rim = (1.0 - smoothstep(0.0, 0.075, abs(line))) * smoothstep(0.40, 0.64, fleck.a);
    return Damp(base, rim, paving.y, leak);
}

// South-facing walls (+Z at noon) dry faster after a shower. Heavy rain keeps both faces wet.
float wallMoisture(float shade) {
    float retained = smoothstep(0.35 * (1.0 - shade), 1.0, weather.w);
    return mix(retained, weather.w, rainfall()) * (1.0 - cold());
}

// Moss covers roofs and loose stone in clumps. On the concrete walls of a house it only lives in pores that stay damp.
// Shelter keeps fresh rain off the old streaks without erasing them. Across town a wall is one even colour, where the
// clouds of its tile would look like blotches as large as a storey. Brick keeps more of them, in warm and sooty patches.
void patina(int tag, bool bent, float dist, float rainExposure, inout vec3 color, inout Finish finish) {
    Face face = faceOf(finish.normal, bent);
    bool salt = tag == 0x3c;
    int layer = salt ? BRICK : tag - 0x30;
    Grain surface = material(layer, face, vec2(0.0));
    float far = smoothstep(40.0, 160.0, dist);
    surface.tone = mix(surface.tone, vec3(1.0), (layer == BRICK ? 0.50 : 0.85) * smoothstep(80.0, 240.0, dist));
    vec4 stain = noiseOn(face, 0.053);
    bool wall = face.up.y >= 0.94 && hasWallUV();
    float shade = clamp(0.48 - dot(finish.normal, vec3(0.16, 0.0, wall ? 0.37 : -0.37)), 0.0, 1.0);
    apply(surface, face, color, finish);
    color *= 1.0 + 0.24 * (stain.r - 0.5);
    if (layer == BRICK) color *= 1.0 + far * (stain.g - 0.5) * vec3(0.34, 0.50, 0.56);
    float near = 1.0 - smoothstep(16.0, 79.0, dist);
    if (near <= 0.0) return;
    vec4 fleck = noiseOn(face, 0.69);
    float island = 0.68 * stain.a + 0.32 * fleck.r;
    if (layer == ROOF || (layer == CONCRETE && !wall)) {
        float shadeMoss = smoothstep(0.56, 0.78, island + 0.16 * shade);
        float recess = 1.0 - 0.41 * surface.height;
        float moss = near * shadeMoss * recess;
        color = mix(color, vec3(0.18, 0.23, 0.12), moss * (layer == ROOF ? 0.51 : 0.83));
    }
    if (face.up.y < 0.94) return;
    vec4 streak = noiseOn(Face(face.side, 0.083 * face.up), 0.29);
    float runoff = smoothstep(0.48, 0.735, 0.55 * stain.r + 0.45 * streak.r);
    float drip = smoothstep(0.55, 0.81, streak.a) * smoothstep(0.40, 0.67, stain.a);
    float recess = 1.0 - smoothstep(0.23, 0.87, surface.height);
    Damp wet = wetWall(stain, fleck, streak.a, 0.14 * shade + 0.08 * recess);
    color *= 1.0 - near * (runoff * vec3(0.23, 0.23, 0.19) + drip * vec3(0.20, 0.26, 0.31));
    if (layer == CONCRETE && wall) {
        float moss = max(wet.base, 0.7 * wet.leak) * (0.35 + 0.65 * shade) * smoothstep(0.42, 0.66, 0.6 * fleck.r + 0.4 * recess);
        color = mix(color, vec3(0.20, 0.23, 0.14), 0.42 * near * moss);
    } else if (layer == BRICK) {
        float bloom = max(smoothstep(0.53, 0.745, island), 0.38 * wet.base + 0.60 * wet.rim + 0.42 * wet.leak);
        masonry(salt, recess, fleck, min(1.0, bloom), near, color, finish);
    } else if (layer == PLASTER) {
        float chip = 0.57 * island + 0.28 * fleck.a + 0.15 * streak.r + 0.05 * (wet.base + wet.rim);
        float edge = smoothstep(0.67, 0.71, chip);
        color *= 1.0 - near * 0.24 * edge;
        color = mix(color, vec3(0.55, 0.48, 0.38) * (0.73 + 0.43 * fleck.g), near * smoothstep(0.70, 0.74, chip));
    } else if (layer == PLANKS) {
        float bare = smoothstep(0.54, 0.76, 0.38 * streak.a + 0.39 * island + 0.23 * fleck.g);
        vec3 wood = mix(vec3(0.61, 0.53, 0.43), vec3(0.43, 0.45, 0.39), wet.base * shade);
        color = mix(color, wood * surface.tone, near * bare * 0.78);
    }
    if (!wall) return;
    if (layer == CONCRETE || layer == PLASTER)
        color = mix(color, vec3(0.79, 0.77, 0.70), near * wet.rim * (0.13 - 0.07 * shade));
    float grime = wet.splash + wet.base * recess * (0.25 + 0.60 * fleck.g);
    color *= 1.0 - near * (wet.base * (0.08 + 0.10 * shade) + 0.25 * wet.leak + 0.14 * grime);
    float running = pouring() * max(wet.splash, max(wet.leak, drip));
    float fresh = near * rainExposure * max(running, wallMoisture(shade) * wet.base);
    color *= 1.0 - fresh * vec3(0.19, 0.17, 0.15);
    finish.gloss = mix(finish.gloss, 0.48, fresh * (0.68 - 0.36 * recess));
}

// The baked coat of paint: its shade around one, bare spots and the threshold of rust around zero. A world that is newer
// than its client lacks the layer and keeps the plain coat. The relief fades with the given share.
vec3 paintedSteel(Face face, float share, inout Finish finish) {
    if (textureSize(materialMap, 0).z <= STEEL) return vec3(1.0, 0.0, 0.0);
    float scale = tilesPerMetre[STEEL];
    vec3 at = vec3(pattern(face, scale), STEEL);
    vec2 dx = scale * along(face, stepX), dy = scale * along(face, stepY);
    vec3 coat = sqrt(textureGrad(materialMap, at, dx, dy).rgb);
    vec4 shape = textureGrad(reliefMap, at, dx, dy);
    finish = Finish(tilt(finish.normal, face, share * (shape.xy * 2.0 - 1.004)), mix(finish.gloss, 1.0 - shape.z, share), mix(1.0, shape.w, share));
    return vec3(coat.r / 0.62, coat.g, coat.b - 0.5);
}

// Steel takes road spray but does not wick water. Only exposed paint shines in rain.
// Paint chips and rusts where rain gets to it. Under a canopy the coat keeps its brush marks and scratches,
// but indoors, where no sky is seen, it stays smooth.
void iron(bool bent, float dist, float rainExposure, float sky, inout vec3 color, inout Finish finish) {
    float close = 1.0 - smoothstep(9.0, 62.0, dist), exposed = smoothstep(0.15, 0.65, rainExposure);
    Face face = faceOf(finish.normal, bent);
    finish.gloss = 0.32;
    if (close <= 0.0) return;
    float painted = close * max(exposed, 0.75 * smoothstep(0.06, 0.24, sky)), near = close * exposed;
    vec3 coat = paintedSteel(face, painted, finish);
    vec4 group = noiseOn(face, 0.164);
    vec4 chip = noiseOn(face, 1.58);
    vec4 flow = noiseOn(Face(face.side, 0.105 * face.up), 0.43);
    float splash = 0.0;
    if (face.up.y >= 0.94 && hasWallUV() && uv.y < splashHeight) splash = pavingWater(group.a, chip.g).y;
    float flaking = 0.62 * group.r + 0.24 * chip.a + 0.14 * chip.r + 0.081 * splash + 0.55 * coat.b;
    float rust = smoothstep(0.690, 0.722, flaking);
    float bare = coat.g * smoothstep(0.54, 0.66, 0.7 * group.a + 0.3 * chip.a) * (1.0 - rust);
    float trail = smoothstep(0.51, 0.73, flow.r) * smoothstep(0.43, 0.70, group.a);
    color *= mix(1.0, coat.r, painted) * (1.0 + painted * (group.a - 0.5) * 0.31);
    color *= 1.0 - near * (trail * vec3(0.12, 0.35, 0.47) + 0.22 * splash);
    vec3 oxide = mix(vec3(0.20, 0.09, 0.045), vec3(0.66, 0.33, 0.12), clamp(0.5 + 2.2 * coat.b + 0.7 * (chip.g - 0.5), 0.0, 1.0));
    float lip = smoothstep(0.655, 0.690, flaking) * (1.0 - rust);
    color *= 1.0 - 0.38 * near * lip;
    color = mix(color, oxide, near * rust);
    color = mix(color, vec3(0.30, 0.17, 0.11) * coat.r, near * bare);
    finish.gloss *= 1.0 - near * max(rust, 0.7 * bare);
    float fresh = near * rainExposure * pouring() * splash;
    color *= 1.0 - 0.16 * fresh;
    finish.gloss = mix(finish.gloss, 0.56, fresh * (1.0 - rust));
}
