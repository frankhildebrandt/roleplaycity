#version 330

#include "frame.glsl"
#include "billow.glsl"
#include "waterline.glsl"
// Five vectors for each puff: place and time of birth, speed and life, colour and cover, glow and grit, then its size,
// growth, rise in metres per second and how much of it depends on a puddle. See native/graphics/puffs.hpp.
layout(std140) readonly buffer Puffs {
    vec4 puffs[];
};

const float DRAG = 2.6;     // share of its speed that a puff loses in a second

// Puffs carry no surface normal or road coordinates. Sample a level wheel path at the source.
float puddleAt(vec2 place) {
    vec4 bed = textureLod(noiseMap, fract(place * BED_SCALE), 0.0);
    vec4 detail = textureLod(noiseMap, fract(place * GRIT_SCALE), 0.0);
    return fillPuddle(bed, detail, weather.w, WHEEL_DRAINAGE, 0.0).pool;
}

// The air stops a puff soon and takes it along with the wind. Rain does not reach the road below a roof.
void main() {
    vec4 place = puffs[5 * gl_InstanceID], way = puffs[5 * gl_InstanceID + 1], look = puffs[5 * gl_InstanceID + 2];
    vec4 shine = puffs[5 * gl_InstanceID + 3], form = puffs[5 * gl_InstanceID + 4];
    float age = max(time - place.w, 0.0), turn = min(age / way.w, 1.0);
    float number = 61.0 * fract(place.w) + 13.0 * fract(dot(place.xyz, vec3(0.37, 0.71, 0.53)));
    float slowed = (1.0 - exp(-DRAG * age)) / DRAG, puddle = 0.0;
    if (form.w > 0.0) {
        visitWeather(place.xz);
        puddle = puddleAt(place.xz);
    }
    vec3 middle = place.xyz + way.xyz * slowed;
    middle.y += form.z * age;
    middle.xz += downwind * (2.6 * breeze() * (carried(place.xz, time, age) - 0.65 * slowed));
    float radius = (form.x + form.y * sqrt(turn)) * (0.75 + 0.5 * chance(number)) * (1.0 + 0.35 * form.w * puddle);

    cover = look.w * smoothstep(0.0, 0.06, turn) * (1.0 - turn) * sqrt(1.0 - turn) * mix(1.0, 0.55 + 0.9 * puddle, form.w);
    grit = shine.w;
    near = clamp(9.0 * (form.x + form.y), 0.6, 3.2);
    billow(middle, radius, look.rgb, 6.2832 * chance(number + 0.3) + (chance(number + 0.5) - 0.5) * age, number);
    cover *= 1.0 - form.w * surroundings(vec3(0.0)).y;
    lit += shine.rgb * pow(form.x / radius, 3.0);
}
