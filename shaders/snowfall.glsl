#include "flakes.glsl"

// A flake sinks slowly along the column of a raindrop, sways and drifts with the wind. Expand it to a triangle around a
// disc that faces the camera. The corner counts in radii of the disc.
vec3 flake(out vec2 corner) {
    float seed = vertexTexCoord2.y, turn = 6.2832 * fract(37.0 * vertexTexCoord2.x);
    float height = fract(vertexTexCoord2.x - time * (0.105 + 0.045 * seed)) * 11.0;
    float strong = gust(gustPhase(vertexPosition.xz, time), time);
    vec3 point = vertexPosition + vec3(0.0, height, 0.0);
    point.xz += (0.15 + 0.45 * breeze() * strong) * downwind * height;
    point.xz += 0.16 * vec2(sin(1.3 * time + turn), cos(1.7 * time * (0.7 + 0.6 * seed) + turn));
    vec3 toward = eye - point;
    float away = max(length(toward), 0.05);
    vec3 right = normalize(vec3(toward.z, 0.0, -toward.x) + 0.0001), up = cross(toward / away, right);
    corner = vec2(1.7320508 * vertexTexCoord.x, 3.0 * vertexTexCoord.y - 1.0);
    float radius = 0.007 + 0.008 * fract(91.0 * seed) + 0.0011 * away;
    return point + (right * corner.x + up * corner.y) * radius - origin;
}
