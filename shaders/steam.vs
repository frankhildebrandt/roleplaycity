#version 330

#include "frame.glsl"
#include "billow.glsl"
uniform vec4 plumes[64];    // place and width of the opening, colour and strength. See plumes.hpp

const int puffs = 24;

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

    cover = look.w * smoothstep(0.0, 0.12, age) * (1.0 - age) * (1.0 - age) * (1.0 + 0.35 * weather.y);
    grit = 0.0;
    near = 1.6;
    billow(middle, radius, look.rgb, angle + (chance(number + 0.5) - 0.5) * 2.0 * age, number);
}
