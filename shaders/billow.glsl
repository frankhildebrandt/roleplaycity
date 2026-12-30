// A round piece of mist, dust or smoke that turns towards the camera and takes the light of its place.
#include "lamp_block.glsl"
#include "spot_lobe.glsl"
#include "wind.glsl"
uniform int lampCount;
out vec2 corner;
out vec2 grain;             // where this puff reads the noise
out vec3 lit;
flat out float cover;
flat out float away;        // metres along the view axis
flat out float depth;       // half the thickness of the puff
flat out float grit;        // one for drops and grains instead of a soft cloud
flat out float near;        // metres in front of the eye at which it has cleared
vec3 position, offset;

#include "projection.glsl"
#include "light.glsl"
#include "daylight.glsl"
#include "shadows.glsl"
#include "surroundings.glsl"
#include "air.glsl"

float chance(float seed) {
    return fract(sin(seed) * 4375.85);
}

// It sends light in all directions, and a little more of it onwards. A thick puff is darker on its far side.
vec3 daylightIn(vec3 outward, vec3 ray) {
    float wrap = 0.62 + 0.38 * dot(outward, sun);
    float through = pow(max(dot(ray, sun), 0.0), 6.0);
    vec3 dome = domeLight * (0.80 + 0.20 * outward.y) * gorge(surroundings(vec3(0.0)), away);
    return dome + sunLight * sunlight(vec3(0.0)) * (0.62 * wrap + 0.45 * through);
}

// The share of its light that a headlight sends here, given the way from the lamp.
float coneIn(int i, vec3 path) {
    if (lamp[i].place > -1.5) return 1.0;
    Spot spot = spots[int(-1.5 - lamp[i].place)];
    vec3 right = vec3(spot.right.x, 0.0, spot.right.y), up = cross(right, spot.axis);
    float open = 1.0 - smoothstep(spot.stop + 0.3, spot.stop + 0.6, dot(path, spot.axis));
    return open * max(twinLobe(path, spot, right, up) - 0.002, 0.0);
}

// All street lamps and headlights around a point. The ones in rooms stay behind their walls.
vec3 lampsIn(vec3 outward, vec3 ray) {
    vec3 sum = vec3(0.0);
    for (int i = 0; i < lampCount; ++i) {
        vec3 path = lamp[i].position - position;
        float d2 = dot(path, path), edge = d2 * lamp[i].edge;
        bool cone = lamp[i].place < -1.5;
        if (edge >= 1.0 || (lamp[i].halo == 0.0 && !cone)) continue;
        float falloff = 1.0 - edge * edge, inverse = inversesqrt(max(d2, 0.0001));
        float wrap = 0.62 + 0.38 * dot(outward, path) * inverse;
        float through = cone ? pow(max(dot(ray, path) * inverse, 0.0), 6.0) : 0.0;
        sum += lamp[i].light * (1.6 * (wrap + through) * falloff * falloff * coneIn(i, -path) / (1.0 + d2 * lamp[i].core));
    }
    return sum;
}

// Set the corner of the square and everything the fragments need. The number tells puffs apart.
void billow(vec3 middle, float radius, vec3 color, float spin, float number) {
    vec3 ray = middle - eye;
    vec3 forward = vec3(viewProjection[0][3], viewProjection[1][3], viewProjection[2][3]);
    away = dot(forward, ray);
    depth = radius;
    corner = vec2(gl_VertexID & 1, gl_VertexID >> 1) * 2.0 - 1.0;
    grain = mat2(cos(spin), sin(spin), -sin(spin), cos(spin)) * corner * 0.09 + vec2(chance(number + 0.1), chance(number + 0.9));

    vec3 upper = vec3(viewProjection[0][1], viewProjection[1][1], viewProjection[2][1]);
    vec3 up = normalize(upper - forward * dot(upper, forward)), right = cross(forward, up);
    vec3 outward = right * corner.x + up * corner.y;
    position = middle + outward * radius;
    offset = position - origin;
    gl_Position = viewProjection * vec4(offset, 1.0);
    gl_ClipDistance[0] = 1.0;

    setDaylight(position.xz);
    vec3 toward = ray / max(length(ray), 0.001);
    vec3 normal = normalize(outward - 0.5 * forward);
    lit = color * (daylightIn(normal, toward) + lampsIn(normal, toward));
    vec3 haze = hazeAt(length(ray));
    lit = mix(lit, airColor(toward), haze);
}
