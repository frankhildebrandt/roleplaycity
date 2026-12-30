// The ear tips extend the stocking's actual edge, including its filtered seam.
float catEars(float u) {
    return max(0.0, 0.027 - 1.65 * abs(0.46 * abs(u) - 0.033));
}

// Embroider a single face around the front meridian, measured from the straight welt.
vec3 catKnit(vec3 cloth, vec2 at, vec2 pixel, float depth) {
    float x = 0.46 * abs(at.x);
    float w = max(0.46 * pixel.x, pixel.y);
    float ear = max(depth - 0.0035, abs(x - 0.033) - 0.49 * (depth + 0.014));
    float pink = 1.0 - smoothstep(-w, w, ear);
    vec2 eye = vec2(x - 0.023, depth - 0.024);
    eye.x = 1.38 * (eye.x + 0.24 * eye.y);
    float face = min(length(eye) - 0.0058, length(vec2(x, depth - 0.036)) - 0.0034);
    float smile = abs(length(vec2(x - 0.005, max(0.0, depth - 0.039))) - 0.005);
    float mouth = stockingLine(smile, 0.0016, w) * smoothstep(0.037 - w, 0.037 + w, depth);
    float whisker = abs(depth - 0.039) - 0.006 - 0.31 * (x - 0.035);
    float tips = stockingLine(x - 0.037, 0.009, w);
    float white = max(mouth, max(1.0 - smoothstep(-w, w, face), tips * stockingLine(whisker, 0.0019, w)));
    float rings = stockingLine(abs(at.y - 0.211) - 0.006, 0.0039, pixel.y);
    cloth = mix(cloth, vec3(1.0, 0.64, 0.70), pink);
    return mix(cloth, vec3(1.0, 0.975, 0.94), max(white, rings));
}

// A long stem above the crossbar with a pierced lozenge at each end.
float crossStitch(vec2 p, float w) {
    p.x = abs(p.x);
    float stem = max(p.x, abs(p.y - 0.105) - 0.044);
    float bar = max(p.x - 0.020, abs(p.y - 0.127));
    vec2 tip = vec2(p.x, abs(abs(p.y - 0.105) - 0.052));
    float vertical = abs(1.45 * tip.x + tip.y - 0.009);
    float side = abs(abs(p.x - 0.025) + 1.3 * abs(p.y - 0.127) - 0.006);
    float outline = min(vertical, side);
    float jewel = length(vec2(p.x, p.y - 0.127)) - 0.004;
    float line = min(min(stem, bar) - 0.002, min(outline - 0.0016, jewel));
    return 1.0 - smoothstep(-w, w, line);
}

// Open only the outer side. Two interlaced rows bridge the gap from the welt to the ankle.
vec3 crossKnit(vec3 cloth, vec2 at, vec2 pixel, float depth, float width, inout float density) {
    float side = 0.44 * (at.x - 0.218);
    float w = max(0.44 * pixel.x, pixel.y);
    float end = min(depth - max(0.036, width), at.y - 0.136);
    float panel = smoothstep(-w, w, min(end, 0.028 - abs(side)));
    float weave = 27.0 * at.y;
    float thread = 0.068;
    float footprint = 27.0 * pixel.y + 7.92 * pixel.x;
    float a = stockingStripe(weave + 18.0 * side, thread, footprint);
    float b = stockingStripe(weave - 18.0 * side, thread, footprint);
    float laces = a + (1.0 - a) * b;
    density *= 1.0 - panel * (1.0 - laces);
    float seam = stockingLine(abs(side) - 0.031, 0.002, w) * smoothstep(-w, w, end);
    cloth *= 1.0 - 0.30 * seam + 0.15 * panel * a;
    float silver = crossStitch(vec2(0.46 * at.x, depth), w);
    return mix(cloth, vec3(0.90, 0.91, 0.94), silver);
}
