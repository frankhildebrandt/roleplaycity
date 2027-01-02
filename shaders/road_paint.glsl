// Thin lines lie on a wider strip that also shows the road beside them, so a line far away turns pale instead of
// breaking up into dashes. Blue counts the way across the strip, red names the paint and green the road below.
// Keep the codes in step with klint/lanes/line.lua.
const vec3 LINE_WHITE = vec3(0xbf, 0xb9, 0xa6) / 255.0, LINE_YELLOW = vec3(0xbf, 0x91, 0x3b) / 255.0;
const float LINE_REACH = 0.512;

bool isLine() {
    return tagged(0x1f) && tint.r < 0.1;
}

bool lineOnBridge() {
    return tint.g > 0.02 && tint.g < 0.05;
}

// Thick paint splits into plates. Tyres grind it off the tallest chips first, until only the pits stay filled.
float paintLeft(float tread, Grain chips) {
    float scale = 4.3 * tilesPerMetre[WEAR];
    vec2 dx = stepX.xz * scale, dy = stepY.xz * scale;
    float split = textureGrad(materialMap, vec3(ground(scale), WEAR), dx, dy).r;
    float pixel = max(length(stepX.xz), length(stepY.xz));
    float worn = -0.02 + 0.20 * tread + 0.34 * (noiseOn(level, 0.19).r - 0.5);
    float soft = mix(0.07, 0.26, smoothstep(0.004, 0.05, pixel));
    float bare = smoothstep(-soft, soft, chips.height - 0.78 + worn);
    return (1.0 - bare) * (1.0 - 0.6 * split);
}

// Tyres cross the bars of a zebra where the lanes of an avenue run. Elsewhere the wear is even.
float paintTread() {
    if (!isLine() && !painted(LINE_WHITE)) return 0.3;
    float across = avenueHere(isLine() && lineOnBridge()).across;
    return across < KERB ? wheelPath(laneMiddle(across)) : 0.3;
}

// The road under a line has the colour of the mesh around it.
vec3 lineBed() {
    return tint.g < 0.02 ? AVENUE : lineOnBridge() ? BRIDGE : tint.g < 0.1 ? STREET : HIGHWAY;
}

void roadPaint(vec3 paint, float cover, Grain chips, inout vec3 color, inout Finish finish) {
    float left = cover * paintLeft(paintTread(), chips);
    color = mix(color, paint * (0.90 + 0.10 * chips.tone), left);
    finish.gloss = mix(finish.gloss, 0.16, left);
}

// Everything else painted on the ground stands on its own geometry.
void markings(inout vec3 color, inout Finish finish) {
    Grain chips = dryGrain(material(ASPHALT, level, vec2(0.0)));
    vec3 paint = color;
    color = vec3(0.34);
    apply(chips, level, color, finish);
    roadPaint(paint, 1.0, chips, color, finish);
}

void paintedLine(Grain chips, inout vec3 color, inout Finish finish) {
    float pixel = max(length(vec2(dFdx(tint.b), dFdy(tint.b))) * LINE_REACH, 0.001);
    bool yellow = tint.r > 0.03;
    float cover = hairline((tint.b - 0.5) * LINE_REACH, tint.g > 0.1 ? 0.07 : 0.05, pixel);
    cover = (yellow ? sqrt(cover) : cover) * (1.0 - smoothstep(0.24, yellow ? 1.20 : 0.60, pixel));
    if (cover <= 0.0) return;
    roadPaint(yellow ? LINE_YELLOW : LINE_WHITE, cover, chips, color, finish);
}
