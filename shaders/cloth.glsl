// Cloth is held along one edge. The second texture coordinates carry the free length up to a point, the kind of cloth
// and its heading, see native/graphics/cloth.hpp. Flags sink and trail behind the pole in a calm and stream out in a
// storm. Hems of awnings and pennants flutter below their edge, washing and banners swing there as a whole.
struct Sway {
    vec3 shift, lean, across;   // lean is added to the normal, as far as it faces across the cloth
};

bool isCloth(vec2 held) {
    return held.y <= -8.0;
}

// A flag moves within its own plane as it sinks. Waves run along it and grow towards the free end.
Sway flagSway(float loose, vec3 along, vec3 across, vec2 place, float seconds) {
    vec2 pole = place - along.xz * loose;
    float speed = breeze() * gust(gustPhase(pole, seconds), seconds), full = min(speed, 1.0);
    float sag = 1.25 * exp(-3.6 * speed), start = dot(pole, vec2(1.7, 2.3));
    float slow = 4.6 * loose - 6.1 * seconds + start, quick = 8.3 * loose - 13.7 * seconds + 1.6 * start;
    float grown = 1.0 - exp(-1.3 * loose), swing = 0.24 * full * dot(across.xz, downwind);
    vec2 height = vec2(0.07 + 0.06 * full, 0.045 * full);
    float wave = dot(height, vec2(sin(slow), sin(quick)));
    float slope = swing + grown * dot(height * vec2(4.6, 8.3), vec2(cos(slow), cos(quick)))
                + 1.3 * (1.0 - grown) * wave;
    vec3 shift = loose * (along * (cos(sag) - 1.0) - vec3(0.0, sin(sag), 0.0)) + across * (loose * swing + grown * wave);
    return Sway(shift, -slope * along, across);
}

// The wind pushes cloth as far as it blows across it and lets it flutter. A sheet stays nearly flat, because it may
// consist of two triangles with a painted border in front.
Sway hemSway(float loose, bool sheet, vec3 along, vec3 across, vec2 place, float seconds) {
    float speed = breeze() * gust(gustPhase(place, seconds), seconds);
    float phase = (sheet ? 0.2 : 3.1) * dot(place, along.xz) - (sheet ? 2.6 : 4.7) * seconds;
    float flutter = 0.7 * sin(phase) + 0.3 * sin((sheet ? 1.0 : 2.3) * phase - 3.1 * seconds);
    float push = (sheet ? 0.6 : 1.0) * (0.45 * speed * dot(across.xz, downwind) + (0.05 + 0.26 * speed) * flutter);
    float swing = push / sqrt(1.0 + 1.8 * push * push);
    return Sway(loose * (across * swing + vec3(0.0, 1.0 - sqrt(1.0 - swing * swing), 0.0)), vec3(0.0, swing, 0.0), across);
}

// Turn a direction of the model into the world and keep its length.
vec3 placedDirection(vec3 v) {
    return surface == 12 ? turn(v, placedRotation()) : normalize(mat3(model) * v);
}

// How the cloth of the current vertex moves. The point is at rest and relative to the origin.
Sway placedSway(vec3 point, float seconds) {
    float packed = -vertexTexCoord2.y, heading = mod(packed, 8.0);
    float size = surface == 12 ? placement[2 * gl_InstanceID].w : length(mat3(model)[0]);
    float loose = vertexTexCoord2.x * size;
    vec3 along = placedDirection(vec3(cos(heading), 0.0, sin(heading)));
    vec3 across = placedDirection(vec3(-sin(heading), 0.0, cos(heading)));
    vec2 place = point.xz + origin.xz;
    return packed < 16.0 ? flagSway(loose, along, across, place, seconds)
                         : hemSway(loose, packed >= 24.0, along, across, place, seconds);
}

// Both sides of the cloth keep facing away from each other.
vec3 leaned(vec3 n, Sway sway) {
    n = normalize(n);
    return normalize(n + sway.lean * dot(n, sway.across));
}
