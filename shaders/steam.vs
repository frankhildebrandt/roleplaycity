#version 330

#include "frame.glsl"
#include "lamp_block.glsl"
#include "wind.glsl"
uniform int lampCount;
uniform vec4 plumes[64];    // place and width of the opening, colour and strength. See plumes.hpp
out vec2 corner;
out vec2 grain;             // where this puff reads the noise
out vec3 lit;
flat out float cover;
flat out float away;        // metres along the view axis
flat out float depth;       // half the thickness of the puff
vec3 position, offset;

#include "projection.glsl"
#include "light.glsl"
#include "daylight.glsl"
#include "shadows.glsl"
#include "surroundings.glsl"
#include "air.glsl"

const int puffs = 24;

float chance(float seed) {
    return fract(sin(seed) * 4375.85);
}

// Steam sends light in all directions, and a little more of it onwards. A thick puff is darker on its far side.
vec3 daylightIn(vec3 outward, vec3 ray) {
    float wrap = 0.62 + 0.38 * dot(outward, sun);
    float through = pow(max(dot(ray, sun), 0.0), 6.0);
    vec3 dome = domeLight * (0.80 + 0.20 * outward.y) * gorge(surroundings(vec3(0.0)), away);
    return dome + sunLight * sunlight(vec3(0.0)) * (0.62 * wrap + 0.45 * through);
}

// All lamps in the open around a point. The ones in rooms stay behind their walls.
vec3 lampsIn(vec3 outward) {
    vec3 sum = vec3(0.0);
    for (int i = 0; i < lampCount; ++i) {
        vec3 path = lamp[i].position - position;
        float d2 = dot(path, path), edge = d2 * lamp[i].edge;
        if (edge >= 1.0 || lamp[i].halo == 0.0) continue;
        float falloff = 1.0 - edge * edge;
        float wrap = 0.62 + 0.38 * dot(outward, path) * inversesqrt(max(d2, 0.0001));
        sum += lamp[i].light * (1.6 * wrap * falloff * falloff / (1.0 + d2 * lamp[i].core));
    }
    return sum;
}

// Every puff follows from the time alone. It leaves the opening, slows down as it cools, grows and drifts with the
// gusts that passed since then.
void main() {
    vec4 place = plumes[2 * (gl_InstanceID / puffs)], look = plumes[2 * (gl_InstanceID / puffs) + 1];
    float size = place.w, life = 3.4 + 2.2 * size;
    float seed = fract(dot(place.xyz, vec3(0.37, 0.71, 0.53)));
    float turn = time / life + seed + float(gl_InstanceID % puffs) / float(puffs);
    float age = fract(turn), number = floor(turn) + 17.0 * float(gl_InstanceID % puffs) + 91.0 * seed;
    float radius = size * (0.55 + 2.3 * age) * (0.75 + 0.5 * chance(number));
    float angle = 6.2832 * chance(number + 0.3), spread = size * (0.15 + 0.9 * age);
    vec3 middle = place.xyz;
    middle.y += (1.1 + 0.7 * size) * life * age * (1.0 - 0.36 * age) + 0.3 * size;
    middle.xz += downwind * (2.6 * breeze() * carried(place.xz, time, life * age));
    middle.xz += vec2(cos(angle), sin(angle)) * spread * chance(number + 0.7);

    vec3 ray = middle - eye;
    away = dot(vec3(viewProjection[0][3], viewProjection[1][3], viewProjection[2][3]), ray);
    depth = radius;
    cover = look.w * smoothstep(0.0, 0.12, age) * (1.0 - age) * (1.0 - age) * (1.0 + 0.35 * weather.y);
    corner = vec2(gl_VertexID & 1, gl_VertexID >> 1) * 2.0 - 1.0;
    float spin = angle + (chance(number + 0.5) - 0.5) * 2.0 * age;
    grain = mat2(cos(spin), sin(spin), -sin(spin), cos(spin)) * corner * 0.09 + vec2(chance(number + 0.1), chance(number + 0.9));

    vec3 forward = vec3(viewProjection[0][3], viewProjection[1][3], viewProjection[2][3]);
    vec3 upper = vec3(viewProjection[0][1], viewProjection[1][1], viewProjection[2][1]);
    vec3 up = normalize(upper - forward * dot(upper, forward)), right = cross(forward, up);
    vec3 outward = right * corner.x + up * corner.y;
    position = middle + outward * radius;
    offset = position - origin;
    gl_Position = viewProjection * vec4(offset, 1.0);
    gl_ClipDistance[0] = 1.0;

    setDaylight();
    vec3 toward = ray / max(length(ray), 0.001);
    vec3 normal = normalize(outward - 0.5 * forward);
    lit = look.rgb * (daylightIn(normal, toward) + lampsIn(normal));
    lit = mix(lit, airColor(toward), hazeAt(length(ray)));
}
