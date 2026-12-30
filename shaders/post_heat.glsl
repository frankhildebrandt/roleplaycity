// Hot air bends the light that passes through it. The picture only moves behind it, by a few pixels at most.
uniform vec3 rayRight;      // a world ray through the picture, one metre deep, see view_rays.hpp
uniform float heatStrength; // of the air above hot ground
uniform vec3 rayUp;
uniform float eyeAbove;     // height of the eye above that ground
uniform vec3 rayForward;
uniform float heatPhase;    // seconds, repeats every 20 pi. All speeds below are multiples of 0.1.
uniform vec4 columns[16];   // two for each column of hot air, see hot_air.hpp
uniform int columnCount;

const float hotLayer = 1.2;                 // metres in which the air cools down
const float calmUntil = 28.0, fullFrom = 75.0; // metres, nothing closer moves above hot ground

// Smooth layers that rise and tear, from -1 to 1.
vec2 ripple(vec2 p) {
    vec2 bend = sin(vec2(1.3 * p.y + 1.9 * heatPhase, 0.9 * p.x + 1.4 * heatPhase));
    float side = sin(1.7 * p.x + 1.2 * bend.x + 2.3 * heatPhase);
    float rise = 0.6 * sin(2.1 * p.y + 1.4 * bend.y - 4.7 * heatPhase) +
                 0.4 * sin(3.7 * p.y + 1.1 * p.x - 1.5 * bend.x - 6.9 * heatPhase);
    return vec2(0.4 * side, rise);
}

float layerBelow(float height) {
    return sign(height) * hotLayer * (1.0 - exp(-abs(height) / hotLayer));
}

// Metres of hot air on the way to a surface, plus a little for everything far away at eye level, such as roofs.
float hotAir(vec3 ray, float depth) {
    float scale = length(ray), way = min(depth * scale, 500.0), slope = ray.y / scale;
    float climb = slope * way;
    float path = abs(climb) < 0.01 ? way * exp(-abs(eyeAbove) / hotLayer)
                                   : way * (layerBelow(eyeAbove + climb) - layerBelow(eyeAbove)) / climb;
    float level = smoothstep(0.10, 0.0, abs(slope)) * smoothstep(120.0, 400.0, way);
    return smoothstep(8.0, 90.0, path) + 0.3 * level;
}

// The closest surface around a place. The margin covers the soft edges of the picture.
float closestAround(vec2 uv) {
    vec2 margin = 1.6 / vec2(textureSize(depthMap, 0));
    float across = min(depthAt(uv + vec2(margin.x, 0.0)), depthAt(uv - vec2(margin.x, 0.0)));
    float along = min(depthAt(uv + vec2(0.0, margin.y)), depthAt(uv - vec2(0.0, margin.y)));
    return min(depthAt(uv), min(across, along));
}

// Waves have their place among the directions around the eye, so they stay put when the camera turns.
vec2 overGround(vec2 uv, float depth) {
    if (heatStrength <= 0.0 || depth < calmUntil) return vec2(0.0);
    vec3 ray = rayForward + (uv.x * 2.0 - 1.0) * rayRight + (uv.y * 2.0 - 1.0) * rayUp;
    vec2 place = vec2(270.0 * atan(ray.x, -ray.z), 480.0 * ray.y / length(ray));
    float amount = heatStrength * min(hotAir(ray, depth), 1.0) * smoothstep(calmUntil, fullFrom, depth);
    vec2 shift = 0.0013 * amount * ripple(place) * 0.5 * focalScale();
    return shift * smoothstep(calmUntil, fullFrom, closestAround(uv + shift));
}

vec2 inColumn(int i, vec2 uv, float depth, vec2 size) {
    vec4 line = columns[2 * i], form = columns[2 * i + 1];
    if (depth < form.z) return vec2(0.0);
    vec2 aspect = vec2(size.x / size.y, 1.0), from = (uv - line.xy) * aspect, axis = (line.zw - line.xy) * aspect;
    float along = clamp(dot(from, axis) / dot(axis, axis), 0.0, 1.0);
    float aside = length(from - along * axis) / (form.x * (1.0 + 1.6 * along));
    float amount = form.w * smoothstep(1.0, 0.2, aside) * (1.0 - 0.9 * along);
    if (amount <= 0.0) return vec2(0.0);
    vec2 shift = 0.16 * min(form.x, 0.022) * amount * ripple(1.4 * from / form.x + 7.3 * float(i)) / aspect;
    return closestAround(uv + shift) < form.z ? vec2(0.0) : shift;
}

vec2 heatUV(vec2 uv, vec2 size) {
    float depth = depthAt(uv);
    vec2 shift = overGround(uv, depth);
    for (int i = 0; i < columnCount; ++i) shift += inColumn(i, uv, depth, size);
    return uv + shift;
}
