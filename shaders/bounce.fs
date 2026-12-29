#version 330

#include "projection.glsl"
#include "view_depth.glsl"
#include "view_points.glsl"
out vec4 finalColor;
uniform sampler2D shape;    // direction and distance of every surface
uniform sampler2D light;    // what leaves it

const float HALF_TURN = 3.141593, reach = 4.0, farthest = 70.0;
const int directions = 4, steps = 6;

// Integral of the light that a surface leaning by this angle receives between the eye and this angle.
float gathered(float angle, float lean) {
    return 0.5 * (angle * sin(lean) - 0.5 * cos(2.0 * angle - lean));
}

// Light from one side of the picture. The search starts at the surface itself, and whatever rises closer to the
// eye than everything before it sends its light through the angle that it covers.
vec3 arriving(vec3 center, vec3 normal, vec2 along, float shift) {
    vec3 eye = normalize(-center);
    vec3 side = normalize(vec3(along, 0.0) - eye * dot(vec3(along, 0.0), eye));
    vec2 across = vec2(dot(normal, side), dot(normal, eye));
    float lean = atan(across.x, across.y), lowest = min(lean + 0.5 * HALF_TURN, HALF_TURN) - 0.05;
    vec3 sum = vec3(0.0);
    for (int i = 0; i < steps; ++i) {
        float t = (float(i) + shift) / float(steps);
        vec2 uv = placeOf(center + vec3(along * reach * t * t, 0.0));
        if (any(greaterThan(abs(uv - 0.5), vec2(0.5)))) break;
        vec4 found = textureLod(shape, renderUV(uv), 0.0);
        vec3 delta = pointBehind(uv, found.w) - center;
        float far = max(length(delta), 0.001), angle = acos(clamp(dot(delta, eye) / far, -1.0, 1.0));
        if (angle >= lowest) continue;
        float near = 1.0 - smoothstep(0.4 * reach, reach, far);
        float facing = smoothstep(0.0, 0.25, -dot(delta, found.xyz) / far);
        sum += textureLod(light, renderUV(uv), 0.0).rgb * near * facing * (gathered(lowest, lean) - gathered(angle, lean));
        lowest = mix(lowest, angle, near);
    }
    return sum * length(across);
}

// Collect the light that surfaces nearby send here. Sixteen neighbours share the directions and bounce_blur.fs
// averages exactly these sixteen. Alpha keeps the distance for both later passes.
void main() {
    ivec2 place = ivec2(gl_FragCoord.xy);
    vec4 own = texelFetch(shape, place, 0);
    finalColor = vec4(0.0, 0.0, 0.0, own.w);
    if (own.w > farthest) return;
    vec3 center = pointBehind(renderUV((vec2(place) + 0.5) / vec2(textureSize(shape, 0))), own.w);
    int order = (((place.x + place.y) & 3) << 2) + (place.x & 3);
    float turn = float(order) / 16.0, shift = (float((order * 7 + 3) & 15) + 0.5) / 16.0;
    for (int i = 0; i < directions; ++i) {
        float angle = (float(i) + turn) * 2.0 * HALF_TURN / float(directions);
        finalColor.rgb += arriving(center, own.xyz, vec2(cos(angle), sin(angle)), shift) * 2.0 / float(directions);
    }
    finalColor.rgb *= 1.0 - smoothstep(0.6 * farthest, farthest, own.w);
}
